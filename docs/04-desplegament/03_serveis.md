# ⚙️ Guia de serveis

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · ⚙️ [Desplegament](README.md)  
> ⬅️ [Desplegament dels Sprints 2 i 3 (arquitectura v3)](02_router_i_servidor.md) · [Control de versions i pujades a producció](04_git.md) ➡️
<!-- /nav-top -->

> Configuració de cada servei de la infraestructura.
> Fitxers de configuració: carpeta [`src/sprint1/`](../../src/sprint1/) ([com es despleguen](#01-desplegament-amb-docker-compose)).
> Prerequisit: xarxa i Docker configurats segons [01_mvp_sprint1.md](01_mvp_sprint1.md).
> On va cada servei i per què: [arquitectura.md](../03-arquitectura/arquitectura.md).
>
> ℹ️ **Arquitectura v3 (Sprints 2-3):** tots els serveis són al servidor DMZ `S-NCC`, i el DHCP, el NAT i el firewall al router `R-NCC`. La configuració realment desplegada (xarxes `frontend_net`/`backend_net`, HTTPS, Portainer, Cloudflare) és a [02_router_i_servidor.md](02_router_i_servidor.md), i els fitxers reals a la carpeta [`src/`](../../src/). Els fitxers de `src/sprint1/` i els perfils d'aquesta guia són els del Sprint 1, i continuen sent vàlids com a base de configuració de cada servei.

## Índex

0. [Estat dels serveis i desplegament](#0-estat-dels-serveis)
1. [Usuari comú `bchecker`](#1-usuari-comú-bchecker)
2. [SSH](#2-ssh)
3. [Servidor web (`W-NCC`)](#3-servidor-web-w-ncc)
4. [Base de dades (`B-NCC`)](#4-base-de-dades-b-ncc)
5. [DHCP](#5-dhcp)
6. [DNS (`D-NCC`)](#6-dns-d-ncc)
7. [FTP (`F-NCC`)](#7-ftp-f-ncc)
8. [Aplicació web de consulta](#8-aplicació-web-de-consulta)
9. [Monitor de xarxa](#9-monitor-de-xarxa)
10. [NAT (sortida a Internet)](#10-nat-sortida-a-internet)

---

## 0. Estat dels serveis

Estat a l'arquitectura v3 (detall a [02_router_i_servidor.md](02_router_i_servidor.md#1-estat-general)):

| Servei | Hostname | Màquina | IP | Port(s) | Estat |
| :--- | :--- | :--- | :--- | :--- | :-: |
| Web (HTTP i HTTPS) | `W-NCC` | `S-NCC` | `172.29.88.10` | 80, 443/tcp | ✅ |
| FTP | `F-NCC` | `S-NCC` | `172.29.88.10` | 21, 21000-21010/tcp | ✅ |
| BBDD (CSV carregat) | `B-NCC` | `S-NCC` | Xarxa interna `backend_net` | Cap port publicat | ✅ |
| DNS | `D-NCC` | `S-NCC` | `172.29.88.10` | 53/tcp+udp | ✅ |
| Portainer | `P-NCC` | `S-NCC` | `172.29.88.10` | 9443/tcp (HTTPS) | ✅ |
| Cloudflare Tunnel | `C-NCC` | `S-NCC` | — | Cap (sortint) | ⚠️ Token correcte, sense Internet |
| DHCP | `R-NCC` | Router | `172.29.99.233` | 67/udp | ✅ |
| NAT i firewall | `R-NCC` | Router | — | — | ✅ (permanent) |
| SSH | — | Router i servidor | — | 22/tcp | ✅ |
| Monitor de xarxa | — | — | — | — | ❌ No implementat |

✅ desplegat · ⚠️ parcial · ❌ amb errors · ⏳ pendent

### 0.1 Desplegament amb Docker Compose

Tots els fitxers de configuració són a la carpeta [`src/sprint1/`](../../src/sprint1/) del repositori. Hi ha **un sol `docker-compose.yml`**, i cada servei té un **perfil** segons el servidor on s'executa:

| Perfil | Servidor | Serveis |
| :--- | :--- | :--- |
| `dmz` | `Dockers-DMZ` | `W-NCC` (Web), `F-NCC` (FTP) |
| `bbdd` | `Docker-B-NCC` | `B-NCC` (MySQL) |
| `intranet` | `Dockers-Intranet` | `D-NCC` (DNS), `M-NCC` (Monitor) |

Així el mateix fitxer serveix per al **MVP** (tots els perfils a la mateixa VM) i per a l'**arquitectura final** (cada servidor arrenca només el seu perfil).

```bash
git clone git@github.com:ITB2526-DidacVazquez/P0.0-ASIXc2B-G07-.git
cd P0.0-ASIXc2B-G07-/src

cp .env.example .env          # i editar-lo: contrasenyes i COMPOSE_PROFILES
nano .env

sudo docker compose up -d     # arrenca només els perfils indicats a COMPOSE_PROFILES
sudo docker compose ps
```

Valors del `.env` per a cada cas:

| Variable | MVP (una sola VM) | `Dockers-DMZ` | `Docker-B-NCC` | `Dockers-Intranet` |
| :--- | :--- | :--- | :--- | :--- |
| `COMPOSE_PROFILES` | `dmz,bbdd,intranet` | `dmz` | `bbdd` | `intranet` |
| `WEBAPP_HOST` | `%` | — | `172.29.89.1` | — |
| `DB_BIND_IP` | `127.0.0.1` | — | `172.29.89.10` | — |
| `FTP_ADDRESS` | `172.29.88.10` | `172.29.88.10` | — | — |

> ℹ️ Docker Compose llegeix tot el fitxer encara que un servei no s'arrenqui. Per això, als servidors sense BBDD apareix un avís (*"The MYSQL_ROOT_PASSWORD variable is not set"*). No és cap error.

> 🔐 El fitxer `.env` i `app/config.php` contenen contrasenyes i **no es pugen a GitHub** (estan al `src/sprint1/.gitignore`). Al repositori només hi ha les plantilles `.env.example` i `app/config.example.php`.

---

## 1. Usuari comú `bchecker`

L'enunciat exigeix que **tots els sistemes i aplicacions** tinguin l'usuari:

| Usuari | Contrasenya |
| :--- | :--- |
| `bchecker` | `bchecker121` |

| Sistema | Com es crea |
| :--- | :--- |
| Servidors Linux i `Client-Lin` | `useradd` (vegeu a sota) |
| `Client-Win` (Windows) | `New-LocalUser` (vegeu a sota) |
| MySQL (`B-NCC`) | script `02-usuaris.sh` ([secció 4.3](#43-usuaris-de-mysql)) |
| FTP (`F-NCC`) | variable `USERS` del contenidor ([secció 7](#7-ftp-f-ncc)) |
| Monitor de xarxa | usuari administrador creat al primer accés ([secció 9](#9-monitor-de-xarxa)) |

**Linux:**

```bash
sudo useradd -m -s /bin/bash bchecker
echo 'bchecker:bchecker121' | sudo chpasswd
sudo usermod -aG sudo bchecker
```

**Windows** (PowerShell com a Administrador):

```powershell
$pw = ConvertTo-SecureString "bchecker121" -AsPlainText -Force
New-LocalUser -Name "bchecker" -Password $pw -FullName "bchecker" -PasswordNeverExpires
Add-LocalGroupMember -Group "Administradors" -Member "bchecker"   # "Administrators" si el SO és en anglès
```

> ⚠️ Aquesta contrasenya la fixa l'enunciat per a la correcció. És l'**única** credencial que es pot escriure al repositori; la resta van al fitxer `src/sprint1/.env`, que no es puja.

---

## 2. SSH

### 2.1 Servidor SSH (a cada servidor Linux)

```bash
sudo apt update && sudo apt install -y openssh-server
sudo systemctl enable --now ssh
sudo systemctl status ssh
```

Configuració recomanada a `/etc/ssh/sshd_config.d/10-asix.conf`:

```text
PermitRootLogin no
PasswordAuthentication yes     # necessari perquè bchecker pugui entrar amb contrasenya
PubkeyAuthentication yes
```

```bash
sudo systemctl restart ssh
```

### 2.2 Connexió des dels clients

```bash
ssh bchecker@172.29.99.233        # Router R-NCC (des de la Intranet)
```

A la v3, el firewall del router només permet SSH **cap al mateix router** des de la Intranet. El servidor DMZ `S-NCC` s'administra per la seva targeta de gestió d'IsardVDI (`enp1s0`), i la BBDD des del mateix servidor:

```bash
docker exec -it B-NCC mysql -ubchecker -p
```

Des de Windows 10/11 es pot fer igual des de PowerShell (el client OpenSSH ve instal·lat).

### 2.3 Accés per clau (administradors)

```bash
# Al client
ssh-keygen -t ed25519 -C "admin@asix"
ssh-copy-id bchecker@172.29.88.10
```

> La clau SSH per autenticar el servidor contra **GitHub** es documenta a [04_git.md](04_git.md#2-autenticació-amb-clau-ssh).

---

## 3. Servidor web (`W-NCC`)

Servei `web` del perfil `dmz`. Fa servir la imatge `richarvey/nginx-php-fpm` i serveix la carpeta [`src/sprint1/app/`](../../src/sprint1/app/), que es munta a `/var/www/html`. Així, qualsevol canvi a l'aplicació que arriba amb `git pull` es veu a l'instant.

Comprovació:

```bash
curl -I http://172.29.88.10
curl -I http://www.bchecker.cat
```

---

## 4. Base de dades (`B-NCC`)

Servei `db` del perfil `bbdd` (imatge `mysql:8.0`).

### 4.1 Dades d'origen

**Llistat d'equipaments d'educació de la ciutat de Barcelona** (Open Data BCN):

- Fitxa: <https://opendata-ajuntament.barcelona.cat/data/es/dataset/equipament-educacio/resource/29d9ff10-6892-4f16-9012-d5c4997857e7>
- Descàrrega directa (CSV): <https://opendata-ajuntament.barcelona.cat/data/dataset/f36b60f2-9541-4d08-b0f9-b0a9313fab3d/resource/29d9ff10-6892-4f16-9012-d5c4997857e7/download>

L'script [`src/sprint1/scripts/descarregar_csv.sh`](../../src/sprint1/scripts/descarregar_csv.sh) el descarrega a `src/sprint1/bbdd/csv/`, el passa a UTF-8 si cal, treu els finals de línia de Windows i mostra la capçalera:

```bash
bash src/scripts/descarregar_csv.sh
```

> ⚠️ Comprova que la capçalera que mostra l'script coincideix amb les columnes de [`01-esquema.sql`](../../src/sprint1/bbdd/init/01-esquema.sql). Si no, cal ajustar la taula i la llista de columnes de `03-carrega.sh`.

### 4.2 Creació automàtica de la BBDD

La primera vegada que arrenca, MySQL executa per ordre els scripts de [`src/sprint1/bbdd/init/`](../../src/sprint1/bbdd/init/):

| Fitxer | Què fa |
| :--- | :--- |
| `01-esquema.sql` | Crea la BBDD `equipaments` i la taula `educacio` |
| `02-usuaris.sh` | Crea els usuaris `bchecker` i `webapp` (llegeix les contrasenyes del `.env`) |
| `03-carrega.sh` | Carrega el CSV. Si no hi és, avisa però deixa arrencar MySQL |

El CSV es munta a `/var/lib/mysql-files/`, que és l'única carpeta des d'on MySQL 8 permet importar fitxers (`secure_file_priv`).

> ⚠️ **Aquests scripts només s'executen si `src/sprint1/bbdd/data/` està buida.** Si MySQL ja s'havia arrencat abans, cal esborrar les dades per tornar-los a executar:
>
> ```bash
> sudo docker compose down
> sudo rm -rf bbdd/data
> sudo docker compose up -d
> sudo docker logs B-NCC | grep -i "csv"     # ha de dir: CSV carregat: N files.
> ```

**Carregar el CSV més tard** (si MySQL ja estava en marxa sense CSV):

```bash
bash src/scripts/descarregar_csv.sh
sudo docker exec B-NCC bash /docker-entrypoint-initdb.d/03-carrega.sh
```

> Si la taula ja tenia dades, abans buida-la per no duplicar files: `TRUNCATE TABLE equipaments.educacio;`

### 4.3 Usuaris de MySQL

| Usuari | Contrasenya | Des d'on | Permisos | Per a què |
| :--- | :--- | :--- | :--- | :--- |
| `bchecker` | `bchecker121` | Qualsevol | Tots sobre `equipaments` | Exigit per l'enunciat (administració i correcció) |
| `webapp` | `WEBAPP_PASSWORD` del `.env` | `WEBAPP_HOST` (`172.29.89.1` a l'arquitectura final) | Només `SELECT` | L'aplicació web |

L'usuari `webapp` només pot llegir: si algú ataqués la web, no podria esborrar ni modificar dades. Vegeu la [justificació a l'arquitectura](../03-arquitectura/arquitectura.md#74-la-base-de-dades-en-una-xarxa-a-part).

### 4.4 Comprovació

```bash
sudo docker exec -it B-NCC mysql -ubchecker -pbchecker121 --default-character-set=utf8mb4 -e \
  "SELECT COUNT(*) FROM equipaments.educacio;
   SELECT name, addresses_district_name FROM equipaments.educacio LIMIT 5;"
```

> Sense `--default-character-set=utf8mb4`, la terminal pot mostrar els accents malament (`Gr�cia`), encara que a la BBDD estiguin bé.

### 4.5 Persistència i port

- Les dades es guarden a `src/sprint1/bbdd/data/` (ignorada per Git), així que no es perden si es recrea el contenidor.
- El port 3306 només s'obre a la IP de `DB_BIND_IP`: `127.0.0.1` al MVP (només la mateixa VM) i `172.29.89.10` a l'arquitectura final (només la xarxa aïllada).

---

## 5. DHCP

El servidor DHCP és **`isc-dhcp-server`** al router `R-NCC` i reparteix adreces a la **Intranet** (`enp3s0`), del `.100` al `.200`. La configuració completa i les captures són a [02_router_i_servidor.md §2.2](02_router_i_servidor.md#22-servidor-dhcp).

```bash
sudo apt install -y isc-dhcp-server
```

`/etc/default/isc-dhcp-server`:

```bash
INTERFACESv4="enp3s0"
```

`/etc/dhcp/dhcpd.conf`:

```text
subnet 172.29.99.0 netmask 255.255.255.0 {
  range 172.29.99.100 172.29.99.200;
  option routers 172.29.99.233;
  option domain-name-servers 172.29.88.10, 8.8.8.8;
  option domain-name "asix.local";
  default-lease-time 600;
  max-lease-time 7200;
}
```

```bash
sudo systemctl enable --now isc-dhcp-server
sudo systemctl status isc-dhcp-server
```

Comprovació des d'un client:

```bash
sudo dhclient -v enp1s0     # Linux: ha de rebre una IP entre .100 i .200
```

```powershell
ipconfig /release; ipconfig /renew   # Windows
```

> Al disseny v2 es preveia Kea (`kea-dhcp4-server`). Finalment vam fer servir `isc-dhcp-server`, que era l'opció de la tasca del ProofHub i té una configuració en un fitxer de text simple, fàcil d'entendre i de documentar.

---

## 6. DNS (`D-NCC`)

> ℹ️ **Desplegament real (v3):** la zona que es va desplegar és **`bchecker.cat`** (no `asix.local`), amb `r` i `r-ncc` → `172.29.99.233`. Fitxers reals: [`src/dns/config/`](../../src/servidor/dns/config/). El que segueix descriu els fitxers del Sprint 1.

Servei `dns` del perfil `intranet` (imatge `internetsystemsconsortium/bind9:9.18`). BIND9 és **autoritatiu** de la zona `asix.local` i **reenvia** la resta de consultes a DNS públics. L'enunciat exigeix que resolgui `R-NCC` i `R` (el router).

| Fitxer | Es munta a | Contingut |
| :--- | :--- | :--- |
| [`src/sprint1/dns/config/named.conf`](../../src/sprint1/dns/config/named.conf) | `/etc/bind/named.conf` | Opcions, *forwarders* i declaració de la zona |
| [`src/sprint1/dns/zones/db.asix.local`](../../src/sprint1/dns/zones/db.asix.local) | `/var/lib/bind/db.asix.local` | Registres de la zona (`r`, `r-ncc`, `w-ncc`...) |

> ⚠️ La carpeta `src/sprint1/dns/config` substitueix **tota** la carpeta `/etc/bind` de la imatge. Per això `named.conf` no inclou cap altre fitxer: ha de funcionar sol. Si la carpeta estigués buida, BIND9 no arrencaria.

> 🔁 Cada vegada que es modifica la zona cal **incrementar el serial** i reiniciar: `sudo docker compose restart dns`.

Validar la configuració abans d'arrencar:

```bash
sudo docker run --rm -v $PWD/dns/config:/etc/bind:ro -v $PWD/dns/zones:/var/lib/bind:ro \
  --entrypoint sh internetsystemsconsortium/bind9:9.18 \
  -c 'named-checkconf /etc/bind/named.conf && named-checkzone asix.local /var/lib/bind/db.asix.local'
```

Comprovació:

```bash
dig @172.29.88.10 r.asix.local +short       # 172.29.99.233
dig @172.29.88.10 r-ncc.asix.local +short   # 172.29.99.233
nslookup r-ncc.asix.local 172.29.88.10      # també funciona a Windows
```

> Si el contenidor no arrenca per *"address already in use"*, és `systemd-resolved` ocupant el port 53. Vegeu la solució a la [guia del MVP](01_mvp_sprint1.md#46-port-53-ocupat-a-ubuntu).

---

## 7. FTP (`F-NCC`)

Servei `ftp` del perfil `dmz` (imatge `delfer/alpine-ftp-server`, basada en vsftpd).

- **Usuari:** `bchecker` / `bchecker121` (variable `USERS`).
- **Mode passiu:** ports `21000-21010`. La variable `ADDRESS` (`FTP_ADDRESS` al `.env`) indica la IP que s'anuncia als clients. Sense ella, el mode passiu falla.
- **Carpeta:** `src/sprint1/ftp/`, **separada de la web**. Així, qui entri per FTP no pot modificar ni esborrar l'aplicació.

Comprovació (prova real, no només el port):

```bash
curl -u bchecker:bchecker121 ftp://172.29.88.10/                     # llistar
echo prova > prova.txt
curl -T prova.txt -u bchecker:bchecker121 ftp://172.29.88.10/        # pujar
curl -u bchecker:bchecker121 ftp://172.29.88.10/prova.txt            # baixar
```

---

## 8. Aplicació web de consulta

Aplicació PHP a [`src/sprint1/app/index.php`](../../src/sprint1/app/index.php) que mostra els equipaments d'educació, amb cerca per nom i filtre per districte. Fa servir **consultes preparades** (PDO) per evitar la injecció SQL.

Es connecta amb l'usuari `webapp` (només lectura). Les dades de connexió són a `src/sprint1/app/config.php`, que no es puja a GitHub:

```bash
cd src/app
cp config.example.php config.php
nano config.php
```

| Camp | MVP | Disseny v2 | v3 (actual) |
| :--- | :--- | :--- | :--- |
| `host` | `db` (nom del servei a Docker Compose) | `172.29.89.10` (B-NCC per la xarxa aïllada) | Nom del servei MySQL al `docker-compose.yml` (per la xarxa `backend_net`) |
| `password` | El mateix valor que `WEBAPP_PASSWORD` del `.env` | El mateix | El mateix |

Accés: <http://www.bchecker.cat> o <http://172.29.88.10>.

---

## 9. Monitor de xarxa

> ❌ **v3: no implementat.** Al ProofHub consta com a fet, però al servidor no hi ha cap contenidor de monitor ([S05](../07-proves/evidencies_finals.md#contenidors)). Portainer no el substitueix: vigila contenidors, no la xarxa. La proposta d'Uptime Kuma d'aquesta secció és com s'hauria fet ([estat final §3.4](../01-gestio/estat_final.md#34-monitor-de-xarxa)).

**Uptime Kuma** (servei `monitor` del perfil `intranet`) vigila l'estat de tots els serveis (ping, HTTP, DNS, ports TCP) des d'una interfície web. Les seves dades es guarden a `src/sprint1/monitor/data/`.

Al disseny v2 el monitor anava a `Dockers-Intranet`. A la v3 aniria al servidor `S-NCC` (`172.29.88.10:3001`), i caldria obrir el port 3001 al firewall del router si s'hi ha d'accedir des de la Intranet.

1. Obre <http://172.29.88.10:3001>.
2. Crea l'usuari administrador **`bchecker` / `bchecker121`**.
3. Afegeix els monitors:

| Monitor | Tipus | Destí |
| :--- | :--- | :--- |
| Router | Ping | `172.29.88.233` |
| Web | HTTP(s) | `http://172.29.88.10` |
| DNS | DNS | `r-ncc.<domini>` @ `172.29.88.10` |
| BBDD (indirecte) | HTTP(s) – paraula clau | `http://172.29.88.10`, paraula `equipaments a la base de dades` (si la web mostra dades, la BBDD respon) |
| FTP | TCP Port | `172.29.88.10:21` |
| SSH | TCP Port | `172.29.88.10:22` |

> La BBDD no es pot vigilar directament: està en una xarxa aïllada i des de la Intranet no hi ha cap ruta.

---

## 10. NAT (sortida a Internet)

> ℹ️ A la v3, el NAT i el firewall són a l'script `/etc/iptables-rules.sh` del router, que es carrega en arrencar. Vegeu [02_router_i_servidor.md §2.3](02_router_i_servidor.md#23-firewall) (primera versió) i [§2.4](02_router_i_servidor.md#24-firewall-definitiu-2511) (versió definitiva).

Perquè els clients de la Intranet surtin a Internet a través de la xarxa NAT (`enp1s0`):

```bash
# IP forwarding persistent (vegeu també la guia del MVP)
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-ipforward.conf
sudo sysctl --system

# Emmascarament de la Intranet i la DMZ cap a la xarxa NAT
sudo iptables -t nat -A POSTROUTING -s 172.29.99.0/24 -o enp1s0 -j MASQUERADE
sudo iptables -t nat -A POSTROUTING -s 172.29.88.0/24 -o enp1s0 -j MASQUERADE

# Guardar les regles perquè sobrevisquin a un reinici
sudo apt install -y iptables-persistent
sudo netfilter-persistent save
```

Comprovació des de `Client-Lin`:

```bash
ping -c 3 8.8.8.8
ping -c 3 google.com
```

<!-- nav-bottom -->
---

⬅️ [Desplegament dels Sprints 2 i 3 (arquitectura v3)](02_router_i_servidor.md) · [Control de versions i pujades a producció](04_git.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
