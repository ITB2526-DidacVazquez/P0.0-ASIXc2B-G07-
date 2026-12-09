# 🛠️ Desplegament dels Sprints 2 i 3 (arquitectura v3)

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · ⚙️ [Desplegament](README.md)  
> ⬅️ [Guia de Desplegament de la Infraestructura i MVP (Sprint 1)](01_mvp_sprint1.md) · [Guia de serveis](03_serveis.md) ➡️
<!-- /nav-top -->

> Configuració real del router `R-NCC` i del servidor DMZ `S-NCC`, amb les evidències de cada pas.
> Inclou la feina del Sprint 2 i la del Sprint 3 que ja està documentada (vegeu [proofhub.md](../01-gestio/proofhub.md#5-sprint-2)). Les captures de configuració del Sprint 3 s'afegiran quan l'equip les pugi.
>
> - Per què l'arquitectura és així: [arquitectura.md](../03-arquitectura/arquitectura.md) · [evolucio_arquitectura.md](../03-arquitectura/evolucio_arquitectura.md)
> - Desplegament anterior (MVP, Sprint 1): [guia del MVP](01_mvp_sprint1.md)
> - **Fitxers reals de configuració:** carpeta [`src/`](../../src/) (servidor) i [`src/router/`](../../src/router/) (router)
> - **Captures finals (09/12):** [evidencies_finals.md](../07-proves/evidencies_finals.md)

## Índex

1. [Estat general](#1-estat-general)
2. [Router `R-NCC`](#2-router-r-ncc)
3. [Servidor DMZ `S-NCC`](#3-servidor-dmz-s-ncc)
4. [Clients](#4-clients)
5. [Verificacions](#5-verificacions)
6. [Incidències](#6-incidències)
7. [Pendents](#7-pendents)
8. [Captures](#8-captures)

---

## 1. Estat general

Estat a 25/11 (última sessió de l'informe tècnic de l'equip):

| Element | Màquina | Estat | Secció |
| :--- | :--- | :-: | :--- |
| Enrutament i NAT | `R-NCC` | ✅ | [§2.1](#21-interfícies-i-enrutament) |
| DHCP (`isc-dhcp-server`) | `R-NCC` | ✅ | [§2.2](#22-servidor-dhcp) |
| Firewall (`iptables`) amb sortida a Internet | `R-NCC` | ✅ | [§2.3](#23-firewall) · [§2.4](#24-firewall-definitiu-2511) |
| Firewall permanent en arrencar | `R-NCC` | ✅ | [§2.4](#24-firewall-definitiu-2511) |
| Hostname `R-NCC` | `R-NCC` | ✅ | [§2.5](#25-hostname) |
| Hostname `S-NCC` | `S-NCC` | ✅ | [§3.1](#31-xarxa-i-hostname) |
| Enllaç de la DMZ entre router i servidor | IsardVDI | ✅ Arreglat després de les captures del 09/12 | [§6](#6-incidències) |
| Web HTTP i HTTPS (`W-NCC`), HTTPS persistent | `S-NCC` | ✅ | [§3.5](#35-https-a-la-web) |
| BBDD (`B-NCC`) amb el CSV carregat | `S-NCC` | ✅ 2.711 files | [§3.3](#33-docker-compose-i-segmentació-de-xarxes) |
| Usuari `root` de MySQL només local | `S-NCC` | ✅ | [§3.3](#33-docker-compose-i-segmentació-de-xarxes) |
| FTP (`F-NCC`) | `S-NCC` | ✅ | [§5](#5-verificacions) |
| DNS (`D-NCC`) amb `R` i `R-NCC` | `S-NCC` | ✅ | [§3.2](#32-resolució-dns-del-servidor) |
| Portainer (`P-NCC`) per HTTPS, amb usuari `bchecker` | `S-NCC` | ✅ | [§3.6](#36-portainer-p-ncc) |
| Cloudflare Tunnel (`C-NCC`) | `S-NCC` | ⚠️ Token correcte, sense Internet | [§3.7](#37-cloudflare-tunnel-c-ncc) |

## 2. Router `R-NCC`

### 2.1 Interfícies i enrutament

| Interfície | Xarxa | IP |
| :--- | :--- | :--- |
| `enp1s0` | NAT / Internet / gestió d'IsardVDI | DHCP |
| `enp2s0` | DMZ | `172.29.88.233/24` |
| `enp3s0` | Intranet | `172.29.99.233/24` (+ una IP secundària per DHCP de la xarxa de gestió d'IsardVDI, sense rutes) |

Netplan real: [`src/router/50-cloud-init.yaml`](../../src/router/netplan/50-cloud-init.yaml). El reenviament de paquets (`net.ipv4.ip_forward = 1`) és permanent a `/etc/sysctl.conf`, i el NAT es fa amb `MASQUERADE` per `enp1s0` (vegeu [§2.4](#24-firewall-definitiu-2511)).

| Interfícies i rutes | Netplan |
| :-: | :-: |
| ![R02](../07-proves/img/final/r02_xarxa.png) | ![R03](../07-proves/img/final/r03_netplan.png) |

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
| ![dhcpd.conf](../07-proves/img/sprint2/s2-router-dhcp-config.png) | ![isc-dhcp-server actiu](../07-proves/img/sprint2/s2-router-dhcp-status.png) |

### 2.3 Firewall

**Primera versió** de l'script `/etc/iptables-rules.sh` (la definitiva és a la [secció 2.4](#24-firewall-definitiu-2511)):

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
| ![iptables-rules.sh](../07-proves/img/sprint2/s2-router-script-firewall.png) | ![iptables -L](../07-proves/img/sprint2/s2-router-iptables.png) |

### 2.4 Firewall definitiu (25/11)

L'script de la [secció 2.3](#23-firewall) era la primera versió i **no deixava sortir a Internet**. A més, en revisar el router es va trobar que hi havia regles afegides a mà, massa obertes (tot el `FORWARD` permès entre totes les xarxes i el NAT duplicat). Es va reescriure `/etc/iptables-rules.sh` (amb còpia de seguretat de l'original):

| Bloc | Regla | Acció |
| :--- | :--- | :-: |
| Polítiques | `INPUT` i `FORWARD` per defecte | DROP |
| | `OUTPUT` per defecte | ACCEPT |
| Bàsiques | Loopback, connexions `ESTABLISHED,RELATED` i ICMP (ping) | ✅ |
| Cap al router | SSH des de la **Intranet** (`enp3s0`) | ✅ |
| | SSH des de la **xarxa de gestió** (`enp1s0`), per administrar-lo en remot | ✅ |
| | DHCP des de la Intranet (UDP 67) | ✅ |
| Intranet → DMZ | Només 53 (DNS), 80 i 443 (web), 21 i 21000-21010 (FTP) | ✅ |
| Sortida a Internet | **Intranet → Internet** i **DMZ → Internet** | ✅ |
| Bloquejos explícits | **DMZ → Intranet**, **Internet → Intranet**, **Internet → DMZ** | ❌ |
| NAT | **Només** `MASQUERADE` per `enp1s0` (eliminats els duplicats i els de `enp2s0`/`enp3s0`) | ✅ |

L'script complet és a [`src/router/iptables-rules.sh`](../../src/router/iptables-rules.sh).

**Firewall permanent:** abans, l'script no es carregava en arrencar. Ara hi ha un servei de `systemd` que l'executa abans que s'aixequi la xarxa ([`src/router/iptables-rules.service`](../../src/router/iptables-rules.service)):

```ini
[Unit]
Description=Firewall R-NCC (carrega /etc/iptables-rules.sh)
Documentation=file:/etc/iptables-rules.sh
DefaultDependencies=no
After=local-fs.target
Before=network-pre.target
Wants=network-pre.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/etc/iptables-rules.sh

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl enable --now iptables-rules.service
```

L'script, al final, desa una còpia de les regles amb `netfilter-persistent save` (`/etc/iptables/rules.v4`). El **servei** `netfilter-persistent` es va deixar **desactivat** en arrencar (09/12): si s'activaven tots dos, les regles de `FORWARD` i el NAT quedaven **duplicats**. Ara l'única font de les regles és `iptables-rules.service`.

| Script (1/3) | Servei en arrencar | Regles carregades |
| :-: | :-: | :-: |
| ![R07](../07-proves/img/final/r07_script_1.png) | ![R08](../07-proves/img/final/r08_servei.png) | ![R05](../07-proves/img/final/r05_firewall_filter.png) |

**Verificació:**

| Comprovació | Resultat |
| :--- | :--- |
| `iptables -S \| grep -P` | `INPUT DROP`, `FORWARD DROP`, `OUTPUT ACCEPT` |
| `systemctl is-enabled iptables-rules.service` | `enabled` |
| `diff /etc/iptables/rules.v4 <(iptables-save)` | Només canvien els comptadors (regles idèntiques) |
| Des de la xarxa de gestió: ports 22, 80 i 3306 del router | 22 obert; 80 i 3306 filtrats (DROP efectiu) |

> ⚠️ **El laboratori no té Internet.** El router no té ruta per defecte: el DHCP d'IsardVDI només dona una ruta cap a la xarxa interna del centre. Es va provar una ruta per defecte temporal i tampoc responien `8.8.8.8` ni `example.com`. Les regles de sortida a Internet són correctes, però **no es poden comprovar contra Internet real** en aquest entorn.

### 2.5 Hostname

El router es deia `isard-Standard-PC-Q35-ICH9-2009`. Ara es diu **`R-NCC`**, com demana l'enunciat:

```bash
sudo hostnamectl set-hostname R-NCC
# i a /etc/hosts:  127.0.1.1  R-NCC
```

Verificat amb `hostnamectl --static` → `R-NCC`.

---

## 3. Servidor DMZ `S-NCC`

### 3.1 Xarxa i hostname

| Interfície | Xarxa | IP | Ús |
| :--- | :--- | :--- | :--- |
| `enp1s0` | Xarxa de gestió d'IsardVDI | DHCP | Administració per SSH |
| `enp2s0` | DMZ | `172.29.88.10/24` | Serveis. Ruta per defecte `via 172.29.88.233` (el router) |

Netplan real: [`src/servidor/50-cloud-init.yaml`](../../src/servidor/netplan/50-cloud-init.yaml).

**Hostname (09/12):** el servidor es deia `ubuntu2404`. Ara es diu **`S-NCC`**:

```bash
sudo hostnamectl set-hostname S-NCC
# /etc/hosts:              127.0.1.1  S-NCC
# /etc/cloud/cloud.cfg:    preserve_hostname: true   (perquè cloud-init no el torni a canviar)
```

> ⚠️ Docker publica els ports a **totes** les interfícies (`0.0.0.0`), també a `enp1s0`. Les proves des de la xarxa de gestió ho confirmen: web, FTP, DNS i Portainer hi responen **sense passar pel firewall del router** ([A02](../07-proves/evidencies_finals.md#servidor-vist-des-de-la-xarxa-de-gestió)). La solució és publicar els ports només a `172.29.88.10`, però s'ha de fer quan funcioni l'enllaç de la DMZ (si no, els serveis quedarien inaccessibles). Vegeu [arquitectura.md §7.11](../03-arquitectura/arquitectura.md#711-la-targeta-de-gestió-del-servidor-dmz).

### 3.2 Resolució DNS del servidor

**Problema:** el servidor no tenia cap DNS configurat ("No DNS servers known") i no resolia noms.

**Primera solució (temporal):** un fitxer a `/etc/resolv.conf.d/`. No era la bona manera, perquè Ubuntu 24.04 fa servir `systemd-resolved`, que **no llegeix** aquesta carpeta.

**Solució definitiva:** indicar el DNS al Netplan de `enp2s0` (`/etc/netplan/50-cloud-init.yaml`):

```yaml
    enp2s0:
      addresses: [172.29.88.10/24]
      routes:
        - to: default
          via: 172.29.88.233
      nameservers:
        addresses: [172.29.88.10]
```

```bash
sudo netplan generate && sudo netplan apply
resolvectl status enp2s0        # Current DNS Server: 172.29.88.10
```

**Zona DNS:** s'hi van afegir els registres que exigeix l'enunciat (i es va pujar el serial de la zona):

```text
$ dig @172.29.88.10 r.bchecker.cat +short
172.29.99.233
$ dig @172.29.88.10 r-ncc.bchecker.cat +short
172.29.99.233
$ dig @172.29.88.10 www.bchecker.cat +short
172.29.88.10
```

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
| `P-NCC` (Portainer) | ✅ | | 9443 (HTTPS) |
| `C-NCC` (Cloudflare) | ✅ | | Cap |

Validació i desplegament:

```bash
docker compose config > /dev/null && echo "compose vàlid"
docker compose up -d
```

**BBDD:** la base de dades `barcelona_edu` té carregat el CSV d'equipaments d'educació (**2.711 files**).

**Usuaris de MySQL:** es va eliminar l'usuari `root@'%'` (root es podia connectar des de qualsevol lloc). Ara només hi ha `root@localhost` i `bchecker@'%'`, i la pàgina de prova de la web (`test_db.php`) es connecta amb `bchecker` en lloc de `root`.

```sql
DROP USER 'root'@'%';
```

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

**HTTPS persistent (25/11):** al principi aquests canvis es van fer dins del contenidor, i es perdrien en tornar-lo a crear. Ara el certificat i la configuració són en carpetes del servidor muntades com a volums:

```yaml
  w-ncc:
    volumes:
      - ./app:/var/www/html
      - ./nginx/ssl:/etc/nginx/ssl:ro                                          # fullchain.pem i privkey.pem (permisos 600)
      - ./nginx/sites/default-ssl.conf:/etc/nginx/sites-enabled/zz-default-ssl.conf:ro
```

Comprovat després de recrear el contenidor: `nginx -t` correcte, HTTPS `200` i certificat `CN=bchecker.cat`.

> 🔐 La clau privada (`privkey.pem`) **no s'ha de pujar mai a GitHub**.

### 3.6 Portainer (`P-NCC`)

Gestió dels contenidors des del navegador. Al principi es publicava pel port 9000 (HTTP, sense xifrar); ara es publica **només pel 9443 (HTTPS)**.

```yaml
  portainer:
    image: portainer/portainer-ce:latest
    container_name: P-NCC
    hostname: P-NCC
    restart: always
    ports:
      - "9443:9443"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - portainer_data:/data
```

| Assistent inicial | Entorn local connectat |
| :-: | :-: |
| ![Portainer assistent](../07-proves/img/sprint2/s2-dmz-portainer-wizard.png) | ![Portainer inici](../07-proves/img/sprint2/s2-dmz-portainer-home.png) |

> ⚠️ Portainer té accés al `docker.sock`: qui hi entri controla tot el servidor. Per això el firewall del router **no** deixa arribar-hi des de la Intranet. Pendent: crear l'usuari **`bchecker`** (l'enunciat el demana a totes les aplicacions).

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
| ![Compose Cloudflare i Portainer](../07-proves/img/sprint2/s2-dmz-compose-cloudflare-portainer.png) | ![Túnel Cloudflare](../07-proves/img/sprint2/s2-dmz-cloudflare-tunnel.png) |

**Estat (09/12):** el **token real** ja és al `.env` (permisos `600`) i Cloudflare l'accepta: el túnel s'inicia sense error d'autenticació. Però el contenidor es reinicia perquè **el laboratori no té Internet**: no pot resoldre ni connectar amb els servidors de Cloudflare. Quan hi hagi sortida a Internet, connectarà sol (`restart: always`). Falta configurar la ruta `bchecker.cat` → `http://w-ncc:80` al tauler de Cloudflare.

![S19](../07-proves/img/final/s19_cloudflare.png)

### 3.8 Fail2ban (intent)

Es va intentar instal·lar `fail2ban` per bloquejar intents d'accés per força bruta a SSH, però va fallar perquè en aquell moment el servidor no tenia sortida a Internet (el router estava aturat):

```text
E: Failed to fetch ... Temporary failure resolving 'es.archive.ubuntu.com'
```

Pendent de tornar-ho a provar quan el router funcioni.

---

## 4. Clients

El client Windows rep la configuració per DHCP del router:

![ipconfig /all al client Windows](../07-proves/img/sprint2/s2-win-ipconfig-dhcp.png)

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
| 1 | Servei DHCP actiu, concessions reals | `R-NCC` | ✅ | [§2.2](#22-servidor-dhcp) |
| 2 | Client Windows rep IP per DHCP | Client | ✅ | [§4](#4-clients) |
| 3 | Firewall amb política DROP, permanent | `R-NCC` | ✅ | [§2.4](#24-firewall-definitiu-2511) |
| 4 | Hostname `R-NCC` | `R-NCC` | ✅ | [§2.5](#25-hostname) |
| 5 | FTP accessible des del router | `R-NCC` | ✅ | ![ftp](../07-proves/img/sprint2/s2-router-ftp-dmz.png) |
| 6 | Web HTTP i HTTPS | `S-NCC` | ✅ `200` | [§3.5](#35-https-a-la-web) |
| 7 | DNS `R`, `R-NCC` i `www.bchecker.cat` | `S-NCC` | ✅ | [§3.2](#32-resolució-dns-del-servidor) |
| 8 | FTP amb `bchecker` | `S-NCC` | ✅ `230 Login successful` | — |
| 9 | Portainer per HTTPS | `S-NCC` | ✅ `200` | [§3.6](#36-portainer-p-ncc) |
| 10 | BBDD amb el CSV i root només local | `S-NCC` | ✅ 2.711 files | [§3.3](#33-docker-compose-i-segmentació-de-xarxes) |
| 11 | Intranet → DMZ (web, DNS, FTP des dels clients) | Clients | ⏳ | L'enllaç ja funciona; falten les captures ([§8](#8-captures)) |
| 12 | Sortida a Internet | Clients i servidor | ⏳ | El laboratori no té Internet ([§2.4](#24-firewall-definitiu-2511)) |
| 13 | Cloudflare Tunnel | `S-NCC` | ⚠️ | Token correcte; no connecta per falta d'Internet ([S19](../07-proves/evidencies_finals.md#cloudflare-tunnel)) |

> Les captures que falten per completar aquestes proves són a la [secció 8](#8-captures).

---

## 6. Incidències

| # | Incidència | Causa | Solució / estat |
| :-: | :--- | :--- | :--- |
| 1 | Serveis sense resposta en separar les xarxes Docker | Serveis amb ports publicats posats només a la xarxa interna | Moure'ls a `frontend_net` ([§3.4](#34-incidència-serveis-que-deixen-de-respondre-en-separar-les-xarxes)) ✅ |
| 2 | HTTPS no funcionava | Faltaven el certificat i l'enllaç a `default-ssl.conf` | Certificat autofirmat, i després en volums ([§3.5](#35-https-a-la-web)) ✅ |
| 3 | El servidor DMZ no resolia noms | Cap DNS configurat | DNS al Netplan ([§3.2](#32-resolució-dns-del-servidor)) ✅ |
| 4 | La VM del router no responia | VM aturada / sense accés des de la xarxa de gestió | Recuperada el 25/11 i configurada ✅ |
| 5 | Regles del router obertes a mà | Proves anteriors que obrien tot el `FORWARD` | Script reescrit i permanent ([§2.4](#24-firewall-definitiu-2511)) ✅ |
| 6 | **L'enllaç de la DMZ no funcionava** | Les targetes `enp2s0` del router i del servidor no eren a la **mateixa xarxa virtual d'IsardVDI** (l'ARP fallava als dos costats) | Connectades a la mateixa xarxa ✅ |
| 7 | Sense Internet al laboratori | L'entorn d'IsardVDI no dona sortida a Internet | No depèn de nosaltres; regles preparades ⏳ |
| 8 | Cloudflare Tunnel en bucle de reinicis | Primer, token no vàlid; després, sense Internet | Token real posat al `.env` (09/12) ✅. Connectarà quan hi hagi Internet ⏳ |
| 9 | No es va poder instal·lar `fail2ban` | Sense Internet | Tornar-ho a provar quan n'hi hagi ⏳ |

## 7. Pendents

| Prioritat | Pendent | On |
| :-: | :--- | :--- |
| 🔴 | **Connectar les dues `enp2s0` (router i servidor) a la mateixa xarxa DMZ** | IsardVDI |
| 🔴 | Provar en calent Intranet → DMZ des dels clients (web, DNS, FTP) | Clients |
| 🟡 | Publicar els ports de Docker només a `172.29.88.10` (ja es pot fer: l'enllaç de la DMZ funciona) | `S-NCC` |
| 🟡 | Fitxer `.env` amb totes les contrasenyes i el token | `S-NCC` |
| 🟡 | Pujar el `docker-compose.yml` real a `src/` (sense contrasenyes) | Repositori |
| 🔴 | Monitor de xarxa (requisit de l'enunciat, no desplegat) | `S-NCC` |
| 🟢 | Ruta de Cloudflare `bchecker.cat` → web (quan hi hagi Internet) | Cloudflare |
| 🟢 | DHCP: canviar el domini a `bchecker.cat` (ara reparteix `asix.local`, que no coincideix amb la zona DNS) | `R-NCC` |
| 🟢 | Comprovació de Portainer al panell web (surt *DOWN*, però funciona pel 9443) | `S-NCC` |
| 🟡 | Documentar la feina marcada com a feta al ProofHub (FTPS, BBDD segmentada, API Flask, script de desplegament) | `S-NCC` |
| 📐 | Port knocking, honeypot, proves amb `nmap` i fail2ban: **no implementats per falta de temps**, documentats com a [proposta](05_seguretat_proposta.md) | `R-NCC` / `S-NCC` |

## 8. Captures

Les captures de la configuració i el funcionament del router i del servidor (09/12) són a [evidencies_finals.md](../07-proves/evidencies_finals.md).

**Encara falten** les proves des dels **clients** de la Intranet (web, DNS, FTP, sortida a Internet i bloqueig de MySQL), ara que l'enllaç de la DMZ funciona:

| # | Màquina | Ordre | Què ha de sortir |
| :-: | :--- | :--- | :--- |
| C1 | Linux | `ip a`, `ip route` i `resolvectl status` | IP per DHCP, gateway `.233`, DNS `.88.10` |
| C2 | Windows i Linux | `nslookup r-ncc.bchecker.cat` / `dig r-ncc.bchecker.cat +short` | `172.29.99.233` |
| C3 | Windows i Linux | Navegador a `https://www.bchecker.cat` | El panell de la web |
| C4 | Linux | Login FTP amb `bchecker`, pujar un fitxer i `ls` | `230 Login successful` |
| C5 | Linux | `nc -zv -w 3 172.29.88.10 3306` | Falla (BBDD no accessible) |
| C6 | Linux | `ssh bchecker@172.29.99.233` | Entra al router |
| D1 | `S-NCC` | `ping -c 3 -W 2 <IP d'un client>` | Sense resposta (la DMZ no entra a la Intranet) |

<!-- nav-bottom -->
---

⬅️ [Guia de Desplegament de la Infraestructura i MVP (Sprint 1)](01_mvp_sprint1.md) · [Guia de serveis](03_serveis.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
