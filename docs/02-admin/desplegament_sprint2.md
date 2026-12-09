# 🛠️ Desplegament dels Sprints 2 i 3 (arquitectura v3)

> Configuració real del router `R-NCC` i del servidor DMZ `S-NCC`, amb les evidències de cada pas.
> Inclou la feina del Sprint 2 i la del Sprint 3 que ja està documentada (vegeu [proofhub.md](../00-gestio/proofhub.md#5-sprint-2)). Les captures de configuració del Sprint 3 s'afegiran quan l'equip les pugi.
>
> - Per què l'arquitectura és així: [arquitectura.md](arquitectura.md) · [evolucio_arquitectura.md](evolucio_arquitectura.md)
> - Desplegament anterior (MVP, Sprint 1): [guia del MVP](MVP_sprint1_infraestructura-config.md)

## Índex

1. [Estat general](#1-estat-general)
2. [Router `R-NCC`](#2-router-r-ncc)
3. [Servidor DMZ `S-NCC`](#3-servidor-dmz-s-ncc)
4. [Clients](#4-clients)
5. [Verificacions](#5-verificacions)
6. [Incidències](#6-incidències)
7. [Pendents](#7-pendents)
8. [Captures pendents](#8-captures-pendents)

---

## 1. Estat general

| Element | Màquina | Estat | Secció |
| :--- | :--- | :-: | :--- |
| Enrutament i NAT | `R-NCC` | ✅ | [§2.1](#21-interfícies-i-enrutament) |
| DHCP (`isc-dhcp-server`) | `R-NCC` | ✅ | [§2.2](#22-servidor-dhcp) |
| Firewall (`iptables`) | `R-NCC` | ⚠️ Falten les regles de sortida a Internet | [§2.3](#23-firewall) |
| Hostname `R-NCC` | `R-NCC` | ⏳ | [§2.5](#25-hostname) |
| Web HTTP i HTTPS (`W-NCC`) | `S-NCC` | ✅ | [§3.5](#35-https-a-la-web) |
| BBDD (`B-NCC`) amb el CSV carregat | `S-NCC` | ✅ 2.711 files | [§3.3](#33-docker-compose-i-segmentació-de-xarxes) |
| FTP (`F-NCC`) | `S-NCC` | ✅ | [§5](#5-verificacions) |
| DNS (`D-NCC`) | `S-NCC` | ✅ | [§3.2](#32-resolució-dns-del-servidor) |
| Portainer (`P-NCC`) | `S-NCC` | ✅ (usuari `bchecker` pendent) | [§3.6](#36-portainer-p-ncc) |
| Cloudflare Tunnel (`C-NCC`) | `S-NCC` | ❌ Token no vàlid | [§3.7](#37-cloudflare-tunnel-c-ncc) |

---

## 2. Router `R-NCC`

### 2.1 Interfícies i enrutament

| Interfície | Xarxa | IP |
| :--- | :--- | :--- |
| `enp1s0` | NAT / Internet (Default d'IsardVDI) | DHCP |
| `enp2s0` | DMZ | `172.29.88.233/24` |
| `enp3s0` | Intranet | `172.29.99.233/24` |

El reenviament de paquets (*IP forwarding*) està activat i el NAT es fa amb `MASQUERADE` per `enp1s0` (vegeu [§2.3](#23-firewall)).

### 2.2 Servidor DHCP

Instal·lació:

```bash
sudo apt install -y isc-dhcp-server
```

**Interfície on escolta** (`/etc/default/isc-dhcp-server`): només la Intranet.

```bash
INTERFACESv4="enp3s0"
```

**Configuració** (`/etc/dhcp/dhcpd.conf`):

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

| Paràmetre | Valor | Per què |
| :--- | :--- | :--- |
| `range` | `.100` – `.200` | Separat de les IPs fixes per evitar conflictes |
| `routers` | `172.29.99.233` | El router és la porta d'enllaç dels clients |
| `domain-name-servers` | `172.29.88.10`, `8.8.8.8` | El nostre DNS i un de públic de reserva |
| `default-lease-time` | 600 s | Concessions curtes: els canvis arriben ràpid als clients mentre muntem la xarxa |

```bash
sudo systemctl enable --now isc-dhcp-server
sudo systemctl status isc-dhcp-server
```

| Configuració | Servei en marxa |
| :-: | :-: |
| ![dhcpd.conf](../05-proves/img/s2-router-dhcp-config.png) | ![isc-dhcp-server actiu](../05-proves/img/s2-router-dhcp-status.png) |

### 2.3 Firewall

Les regles són a l'script `/etc/iptables-rules.sh`:

```bash
#!/bin/bash

# 1. Neteja de regles prèvies
iptables -F
iptables -X
iptables -t nat -F

# 2. Polítiques per defecte: tot el que no es permet, es bloqueja
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# 3. Loopback i connexions ja establertes/relacionades
iptables -A INPUT -i lo -j ACCEPT
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# 4. SSH i DHCP cap al router, només des de la Intranet
iptables -A INPUT -i enp3s0 -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -i enp3s0 -p udp --dport 67:68 -j ACCEPT

# 5. Intranet -> serveis de la DMZ (172.29.88.10)
# A) DNS
iptables -A FORWARD -i enp3s0 -o enp2s0 -p udp --dport 53 -j ACCEPT
iptables -A FORWARD -i enp3s0 -o enp2s0 -p tcp --dport 53 -j ACCEPT
# B) Web HTTP/HTTPS
iptables -A FORWARD -i enp3s0 -o enp2s0 -p tcp --dport 80 -j ACCEPT
iptables -A FORWARD -i enp3s0 -o enp2s0 -p tcp --dport 443 -j ACCEPT
# C) FTP control i passiu
iptables -A FORWARD -i enp3s0 -o enp2s0 -p tcp --dport 21 -j ACCEPT
iptables -A FORWARD -i enp3s0 -o enp2s0 -p tcp --dport 21000:21010 -j ACCEPT

# 6. NAT per sortir a Internet per enp1s0
iptables -t nat -A POSTROUTING -o enp1s0 -j MASQUERADE
```

**Com funciona:**

- **Política DROP:** tot el que no surt a la llista es bloqueja. És més segur que fer-ho al revés (permetre-ho tot i bloquejar el que no volem), perquè un oblit tanca un port en lloc d'obrir-lo.
- **`ESTABLISHED,RELATED`:** les respostes de les connexions permeses tornen sense haver de crear una regla per a cada una.
- **Res de la DMZ cap a la Intranet:** no hi ha cap regla `-i enp2s0 -o enp3s0`, així que la DMZ no pot iniciar connexions cap als clients.
- **El port 3306 (MySQL) i el 9000 (Portainer) no s'obren:** no són accessibles des de la Intranet.

| Script | Regles carregades |
| :-: | :-: |
| ![iptables-rules.sh](../05-proves/img/s2-router-script-firewall.png) | ![iptables -L](../05-proves/img/s2-router-iptables.png) |

### 2.4 Regles pendents: sortida a Internet

Amb la política `FORWARD DROP` i sense cap regla cap a `enp1s0`, **els clients i el servidor DMZ no poden sortir a Internet a través del router**, encara que hi hagi NAT. Cal afegir a l'script, abans del NAT:

```bash
# 7. Sortida a Internet
iptables -A FORWARD -i enp3s0 -o enp1s0 -j ACCEPT   # Intranet -> Internet
iptables -A FORWARD -i enp2s0 -o enp1s0 -j ACCEPT   # DMZ -> Internet
```

**Fer el firewall permanent** (que es carregui en arrencar el router):

```bash
sudo bash /etc/iptables-rules.sh          # carregar les regles
sudo apt install -y iptables-persistent   # desa i restaura les regles en cada arrencada
sudo netfilter-persistent save
```

Comprovació després de reiniciar: `sudo iptables -L FORWARD -n -v`.

### 2.5 Hostname

Ara el router es diu `isard-Standard-PC-Q35-ICH9-2009`. L'enunciat demana `R-NCC`:

```bash
sudo hostnamectl set-hostname R-NCC
```

---

## 3. Servidor DMZ `S-NCC`

### 3.1 Xarxa

| Interfície | Xarxa | IP | Ús |
| :--- | :--- | :--- | :--- |
| `enp1s0` | Xarxa d'IsardVDI | DHCP | Administració per SSH |
| `enp2s0` | DMZ | `172.29.88.10/24` | Serveis. Ruta per defecte `via 172.29.88.233` (el router) |

> ⚠️ Docker publica els ports a totes les interfícies, també a `enp1s0`, i per aquesta xarxa s'hi pot arribar sense passar pel firewall del router. Cal publicar els ports només a la IP de la DMZ (per exemple `"172.29.88.10:80:80"`). Vegeu [arquitectura.md §7.11](arquitectura.md#711-la-targeta-de-gestió-del-servidor-dmz).

### 3.2 Resolució DNS del servidor

**Problema:** el servidor no tenia cap DNS configurat ("No DNS servers known") i no resolia noms.

**Solució aplicada:**

```bash
sudo bash -c 'mkdir -p /etc/resolv.conf.d && echo "nameserver 172.29.88.10" > /etc/resolv.conf.d/10-bchecker.conf'
sudo systemctl restart systemd-resolved
```

**Verificació:**

```text
$ getent hosts www.bchecker.cat
172.29.88.10    www.bchecker.cat
$ dig @172.29.88.10 www.bchecker.cat +short
172.29.88.10
```

> ⚠️ Ubuntu 24.04 fa servir `systemd-resolved`, que **no llegeix** `/etc/resolv.conf.d/` (aquesta carpeta és del paquet `resolvconf`). La manera correcta i permanent és indicar el DNS al Netplan de `enp2s0` i comprovar-ho amb `resolvectl status`:
>
> ```yaml
>     enp2s0:
>       addresses: [172.29.88.10/24]
>       routes:
>         - to: default
>           via: 172.29.88.233
>       nameservers:
>         addresses: [172.29.88.10]
> ```

### 3.3 Docker Compose i segmentació de xarxes

El fitxer és a `/home/isard/proyecto-p00/docker-compose.yml`. Canvis respecte al Sprint 1:

1. **Eliminat** l'atribut obsolet `version: '3.8'`.
2. **Dues xarxes:**
   - `frontend_net` (`bridge`): serveis amb ports publicats.
   - `backend_net` (`bridge`, **`internal: true`**): xarxa interna, sense sortida.
3. **MySQL ja no publica el port 3306.**
4. **Serveis nous:** Portainer (`P-NCC`) i Cloudflare Tunnel (`C-NCC`).

```yaml
# Fragment: xarxes i assignació de serveis
services:
  b-ncc:            # MySQL: només a la xarxa interna, sense "ports:"
    networks: [backend_net]
  w-ncc:            # Web: l'única que és a les dues xarxes
    networks: [frontend_net, backend_net]
  f-ncc:
    networks: [frontend_net]
  d-ncc:
    networks: [frontend_net]
  c-ncc:
    networks: [frontend_net]
  portainer:
    networks: [frontend_net]

networks:
  frontend_net:
    driver: bridge
  backend_net:
    driver: bridge
    internal: true
```

| Contenidor | `frontend_net` | `backend_net` | Ports publicats |
| :--- | :-: | :-: | :--- |
| `W-NCC` (web) | ✅ | ✅ | 80, 443 |
| `B-NCC` (MySQL) | | ✅ | Cap |
| `F-NCC` (FTP) | ✅ | | 21, 21000-21010 |
| `D-NCC` (DNS) | ✅ | | 53 |
| `P-NCC` (Portainer) | ✅ | | 9000 |
| `C-NCC` (Cloudflare) | ✅ | | Cap |

Validació i desplegament:

```bash
docker compose config > /dev/null && echo "compose vàlid"
docker compose up -d
```

**BBDD:** la base de dades `barcelona_edu` té carregat el CSV d'equipaments d'educació (**2.711 files**).

### 3.4 Incidència: serveis que deixen de respondre en separar les xarxes

En el primer intent, alguns serveis van quedar **només** a `backend_net`. Com que és una xarxa interna, Docker no hi publica ports, i van deixar de respondre:

| Servei | Símptoma |
| :--- | :--- |
| Portainer `:9000` | `curl` retornava `000` (sense connexió) |
| DNS `:53` | `dig` retornava *connection refused* |
| FTP `:21` | No responia |

**Solució:** moure els serveis amb ports publicats (`d-ncc`, `f-ncc`, `portainer`) a `frontend_net` i tornar a fer `docker compose up -d`.

**Què vam aprendre:** a `backend_net` només hi ha d'anar el que **no** ha de ser accessible des de fora (la BBDD).

### 3.5 HTTPS a la web

**Problema:** la web no responia per HTTPS (error de TLS). Dins del contenidor `W-NCC`:

1. Només estava activat el *server block* del port 80 (faltava l'enllaç a `default-ssl.conf`).
2. La configuració SSL apuntava a uns certificats que no existien.
3. No hi havia cap certificat.

**Solució:**

```bash
# 1. Certificat autofirmat (RSA 2048, 1 any)
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout /etc/nginx/ssl/privkey.pem -out /etc/nginx/ssl/fullchain.pem \
  -subj '/CN=bchecker.cat' -addext 'subjectAltName=DNS:bchecker.cat,IP:<IP del servidor>'

# 2. Rutes del certificat a default-ssl.conf -> /etc/nginx/ssl/{fullchain,privkey}.pem
# 3. Activar el server block HTTPS
ln -sf /etc/nginx/sites-available/default-ssl.conf /etc/nginx/sites-enabled/default-ssl.conf
# 4. Només protocols segurs: ssl_protocols TLSv1.2 TLSv1.3;
nginx -t && nginx -s reload
```

**Verificació:**

```text
$ docker exec W-NCC nginx -t
nginx: configuration file /etc/nginx/nginx.conf test is successful
$ curl -sk -o /dev/null -w '%{http_code}' https://127.0.0.1/
200
$ echo | openssl s_client -connect 127.0.0.1:443 2>/dev/null | openssl x509 -noout -subject -dates
subject=CN = bchecker.cat
notBefore=Nov 18 16:25:35 2026 GMT
notAfter=Nov 18 16:25:35 2027 GMT
```

> ⚠️ **Aquests canvis es van fer dins del contenidor** i es perdran si `W-NCC` es torna a crear (per exemple, en un `docker compose up -d` després d'un canvi). Cal guardar el certificat i el `default-ssl.conf` en una carpeta del servidor i muntar-los com a volums al `docker-compose.yml`. La clau privada (`privkey.pem`) **no s'ha de pujar mai a GitHub**.

### 3.6 Portainer (`P-NCC`)

Gestió dels contenidors des del navegador, al port 9000.

```yaml
  portainer:
    image: portainer/portainer-ce:latest
    container_name: P-NCC
    hostname: P-NCC
    restart: always
    ports:
      - "9000:9000"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - portainer_data:/data
```

| Assistent inicial | Entorn local connectat (4/6 contenidors en marxa) |
| :-: | :-: |
| ![Portainer assistent](../05-proves/img/s2-dmz-portainer-wizard.png) | ![Portainer inici](../05-proves/img/s2-dmz-portainer-home.png) |

> ⚠️ Portainer té accés al `docker.sock`: qui hi entri controla tot el servidor. Per això el port 9000 **no s'obre** al firewall del router. Pendent: crear l'usuari **`bchecker`** (l'enunciat el demana a totes les aplicacions) i fer servir una contrasenya forta per a l'administrador.

### 3.7 Cloudflare Tunnel (`C-NCC`)

Túnel per publicar la web a Internet amb el domini `bchecker.cat` **sense obrir ports** al router: és el contenidor qui obre la connexió cap a Cloudflare.

```yaml
  c-ncc:
    image: cloudflare/cloudflared:latest
    container_name: C-NCC
    hostname: C-NCC
    restart: always
    command: tunnel --no-autoupdate run --token ${CLOUDFLARE_TOKEN:-TU_TOKEN_AQUI}
    depends_on:
      - w-ncc
```

El token es llegeix de la variable `CLOUDFLARE_TOKEN` del fitxer `.env`, que **no es puja a GitHub**.

| Configuració | Túnel `bchecker-dmz` a Cloudflare |
| :-: | :-: |
| ![Compose Cloudflare i Portainer](../05-proves/img/s2-dmz-compose-cloudflare-portainer.png) | ![Túnel Cloudflare](../05-proves/img/s2-dmz-cloudflare-tunnel.png) |

**Estat:** el túnel `bchecker-dmz` es va crear, però encara **no té rutes** i ara el contenidor es reinicia en bucle perquè el token no és vàlid. Pendent: posar el token correcte al `.env` i configurar la ruta `bchecker.cat` → `http://w-ncc:80`.

### 3.8 Fail2ban (intent)

Es va intentar instal·lar `fail2ban` per bloquejar intents d'accés per força bruta a SSH, però va fallar perquè en aquell moment el servidor no tenia sortida a Internet (el router estava aturat):

```text
E: Failed to fetch ... Temporary failure resolving 'es.archive.ubuntu.com'
```

Pendent de tornar-ho a provar quan el router funcioni.

---

## 4. Clients

El client Windows rep la configuració per DHCP del router:

![ipconfig /all al client Windows](../05-proves/img/s2-win-ipconfig-dhcp.png)

| Camp | Valor rebut |
| :--- | :--- |
| Adreça IPv4 | `172.29.99.101` |
| Porta d'enllaç | `172.29.99.233` |
| Servidor DHCP | `172.29.99.233` |
| Servidor DNS | `172.29.88.10` |
| Sufix DNS | `asix.local` |

---

## 5. Verificacions

| # | Prova | Des d'on | Resultat | Evidència |
| :-: | :--- | :--- | :-: | :--- |
| 1 | Servei DHCP actiu | `R-NCC` | ✅ | [§2.2](#22-servidor-dhcp) |
| 2 | Client Windows rep IP per DHCP | Client | ✅ | [§4](#4-clients) |
| 3 | Regles del firewall carregades | `R-NCC` | ✅ | [§2.3](#23-firewall) |
| 4 | FTP accessible des del router | `R-NCC` | ✅ | ![ftp](../05-proves/img/s2-router-ftp-dmz.png) |
| 5 | Web HTTP | `S-NCC` | ✅ `200` | `curl http://127.0.0.1/` |
| 6 | Web HTTPS | `S-NCC` | ✅ `200` | [§3.5](#35-https-a-la-web) |
| 7 | DNS `www.bchecker.cat` | `S-NCC` | ✅ `172.29.88.10` | [§3.2](#32-resolució-dns-del-servidor) |
| 8 | FTP amb `bchecker` | `S-NCC` | ✅ `230 Login successful` | — |
| 9 | Portainer | `S-NCC` | ✅ `200` | [§3.6](#36-portainer-p-ncc) |
| 10 | BBDD amb el CSV | `S-NCC` | ✅ 2.711 files | [§3.3](#33-docker-compose-i-segmentació-de-xarxes) |
| 11 | Clients surten a Internet | Clients | ⏳ | Pendent de les regles de [§2.4](#24-regles-pendents-sortida-a-internet) |
| 12 | DNS resol `R` i `R-NCC` | Clients | ⏳ | Pendent |
| 13 | Cloudflare Tunnel | `S-NCC` | ❌ | Token no vàlid |

> Les captures que falten per completar aquestes proves són a la [secció 8](#8-captures-pendents).

---

## 6. Incidències

| # | Incidència | Causa | Solució / estat |
| :-: | :--- | :--- | :--- |
| 1 | Serveis sense resposta en separar les xarxes Docker | Serveis amb ports publicats posats només a la xarxa interna | Moure'ls a `frontend_net` ([§3.4](#34-incidència-serveis-que-deixen-de-respondre-en-separar-les-xarxes)) ✅ |
| 2 | HTTPS no funcionava | Faltaven el certificat i l'enllaç a `default-ssl.conf` | Certificat autofirmat i enllaç ([§3.5](#35-https-a-la-web)) ✅ |
| 3 | El servidor DMZ no resolia noms | Cap DNS configurat | Solució temporal aplicada; cal fer-la permanent amb Netplan ([§3.2](#32-resolució-dns-del-servidor)) ⚠️ |
| 4 | **La VM del router es va aturar** | VM aturada a IsardVDI | Sense router no hi ha DHCP, firewall ni sortida a Internet. Cal recuperar-la ⏳ |
| 5 | Cloudflare Tunnel en bucle de reinicis | Token no vàlid | Posar el token correcte al `.env` ⏳ |
| 6 | No es va poder instal·lar `fail2ban` | Sense Internet (router aturat) | Tornar-ho a provar ⏳ |

---

## 7. Pendents

| Prioritat | Pendent | Màquina |
| :-: | :--- | :--- |
| 🔴 | Recuperar la VM del router | `R-NCC` |
| 🔴 | Regles Intranet → Internet i DMZ → Internet i firewall permanent ([§2.4](#24-regles-pendents-sortida-a-internet)) | `R-NCC` |
| 🔴 | Hostname `R-NCC` ([§2.5](#25-hostname)) | `R-NCC` |
| 🟡 | Comprovar que el DNS resol `R` i `R-NCC` | `S-NCC` |
| 🟡 | HTTPS persistent amb volums ([§3.5](#35-https-a-la-web)) | `S-NCC` |
| 🟡 | Publicar els ports només a `172.29.88.10` ([§3.1](#31-xarxa)) | `S-NCC` |
| 🟡 | DNS del servidor amb Netplan ([§3.2](#32-resolució-dns-del-servidor)) | `S-NCC` |
| 🟡 | Usuari `bchecker` a Portainer ([§3.6](#36-portainer-p-ncc)) | `S-NCC` |
| 🟡 | Usuari `root` de MySQL només des de `localhost` | `S-NCC` |
| 🟡 | Fitxer `.env` amb totes les contrasenyes i el token | `S-NCC` |
| 🟡 | Pujar el `docker-compose.yml` real a `src/` (sense contrasenyes) | Repositori |
| 🟢 | Token i rutes de Cloudflare ([§3.7](#37-cloudflare-tunnel-c-ncc)) | `S-NCC` |
| 🟢 | Documentar el monitor de xarxa (fet al Sprint 3 segons el ProofHub) | `S-NCC` |
| 🟢 | `fail2ban`, port knocking i honeypot (seguretat extra) | `R-NCC` / `S-NCC` |

---

## 8. Captures pendents

Quan el router torni a funcionar i s'hagin aplicat els pendents, cal fer aquestes captures i desar-les a [`docs/05-proves/img/`](../05-proves/img/).

**Normes:** que es vegi el prompt amb l'usuari i el hostname, una captura per ordre, i **mai** contrasenyes ni tokens (no fer `cat .env`; amb MySQL, escriure `-p` i que la demani).

| # | Màquina | Ordre | Què ha de sortir | Fitxer |
| :-: | :--- | :--- | :--- | :--- |
| R1 | `R-NCC` | `hostnamectl` | `Static hostname: R-NCC` | `s2-router-hostname.png` |
| R2 | `R-NCC` | `ip -br a` | Les 3 interfícies amb les seves IPs | `s2-router-ip.png` |
| R3 | `R-NCC` | `sudo cat /etc/netplan/*.yaml` | Configuració de les interfícies | `s2-router-netplan.png` |
| R4 | `R-NCC` | `sysctl net.ipv4.ip_forward` | `= 1` | `s2-router-forwarding.png` |
| R5 | `R-NCC` | `sudo cat /etc/iptables-rules.sh` | L'script amb les regles de sortida a Internet | `s2-router-script-firewall-v2.png` |
| R6 | `R-NCC` | `sudo iptables -L FORWARD -n -v --line-numbers` | Regles carregades amb comptadors > 0 | `s2-router-forward.png` |
| R7 | `R-NCC` | Després de reiniciar: `uptime` i `sudo iptables -L FORWARD -n` | Les regles segueixen | `s2-router-persistencia.png` |
| R8 | `R-NCC` | `sudo cat /var/lib/dhcp/dhcpd.leases` | Concessions dels clients | `s2-router-dhcp-leases.png` |
| S1 | `S-NCC` | `ip -br a`, `ip route` i `resolvectl status` | IP `.88.10`, ruta via `.88.233`, DNS `.88.10` | `s2-dmz-xarxa.png` |
| S2 | `S-NCC` | `cat docker-compose.yml` | Serveis, xarxes i ports lligats a `172.29.88.10` | `s2-dmz-compose-*.png` |
| S3 | `S-NCC` | `docker compose ps` | Tots `Up`, cap `Restarting` | `s2-dmz-compose-ps.png` |
| S4 | `S-NCC` | `docker network inspect <projecte>_backend_net --format '{{.Internal}} {{range .Containers}}{{.Name}} {{end}}'` | `true B-NCC W-NCC` | `s2-dmz-backend-net.png` |
| S5 | `S-NCC` | `docker port B-NCC` i `sudo ss -tlnp \| grep 3306` | No surt res | `s2-dmz-mysql-tancat.png` |
| S6 | `S-NCC` | Fitxer de zona del DNS | Registres `r`, `r-ncc`, `w-ncc`... | `s2-dmz-dns-zona.png` |
| S7 | `S-NCC` | `docker exec -it B-NCC mysql -ubchecker -p -e "SELECT COUNT(*) ..."` | `2711` i files d'exemple | `s2-dmz-bbdd.png` |
| S8 | `S-NCC` | `echo \| openssl s_client -connect 172.29.88.10:443 2>/dev/null \| openssl x509 -noout -subject -dates` | Certificat i dates | `s2-dmz-certificat.png` |
| S9 | `S-NCC` | Portainer → *Users* | Usuari `bchecker` | `s2-dmz-portainer-users.png` |
| C1 | Linux | `ip a`, `ip route` i `resolvectl status` | IP per DHCP, gateway `.233`, DNS `.88.10` | `s2-lin-xarxa.png` |
| C2 | Windows i Linux | `nslookup r-ncc.<domini>` / `dig r-ncc.<domini> +short` | `172.29.99.233` | `s2-win-dns.png`, `s2-lin-dns.png` |
| C3 | Windows i Linux | Navegador a la web per HTTPS | La web amb les dades | `s2-win-web.png`, `s2-lin-web.png` |
| C4 | Linux | Login FTP amb `bchecker`, pujar un fitxer i `ls` | `230 Login successful` | `s2-lin-ftp.png` |
| C5 | Windows i Linux | `ping 8.8.8.8` i `ping google.com` | Respon | `s2-win-internet.png`, `s2-lin-internet.png` |
| C6 | Linux | `nc -zv -w 3 172.29.88.10 3306` | Falla (BBDD no accessible) | `s2-lin-mysql-bloquejat.png` |
| C7 | Linux | `ssh bchecker@172.29.99.233` | Entra al router | `s2-lin-ssh-router.png` |
| D1 | `S-NCC` | `ping -c 3 -W 2 <IP d'un client>` | Sense resposta (la DMZ no entra a la Intranet) | `s2-dmz-no-intranet.png` |

