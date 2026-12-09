# 🏁 Estat final del projecte i treball no acabat

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 📅 [Gestió](README.md)  
> [Guia de correcció: on trobar cada criteri de la rúbrica](guia_rubrica.md) ➡️
<!-- /nav-top -->

> Resum de com queda el projecte a 09/12: què s'ha fet (amb la prova de cada cosa), què no s'ha pogut acabar i **com s'hauria fet**.
>
> Aquest document és honest amb el que falta: preferim explicar què no ha donat temps de fer que no pas donar-ho per fet.

## Índex

1. [Requisits de l'enunciat](#1-requisits-de-lenunciat)
2. [Què hem fet més enllà de l'enunciat](#2-què-hem-fet-més-enllà-de-lenunciat)
3. [Treball no acabat](#3-treball-no-acabat)
4. [Tasques del ProofHub sense evidència](#4-tasques-del-proofhub-sense-evidència)
5. [Valoració](#5-valoració)

---

## 1. Requisits de l'enunciat

| # | Requisit | Estat | Prova |
| :-: | :--- | :-: | :--- |
| 1 | Router `R-NCC` amb 3 xarxes (DMZ, Intranet, NAT) | ✅ | [R01](../07-proves/evidencies_finals.md#identificació-del-sistema) · [R02](../07-proves/evidencies_finals.md#interfícies-rutes-i-veïns) |
| 2 | Web Server `W-NCC` | ✅ | [S14](../07-proves/evidencies_finals.md#web-i-bbdd) · [panell](../07-proves/evidencies_finals.md#panell-per-https) |
| 3 | SSH | ✅ | [R11](../07-proves/evidencies_finals.md#ports-del-router-12) · [A01](../07-proves/evidencies_finals.md#router-vist-des-de-la-xarxa-de-gestió) |
| 4 | BBDD MySQL `B-NCC` amb el CSV d'equipaments carregat | ✅ 2.711 files | [S13](../07-proves/evidencies_finals.md#mysql) |
| 5 | DHCP | ✅ | [R09](../07-proves/evidencies_finals.md#servidor-dhcp) · [client Windows](../04-desplegament/02_router_i_servidor.md#4-clients) |
| 6 | DNS que resol `R-NCC` i `R` | ✅ | [S12](../07-proves/evidencies_finals.md#resolució-dns) |
| 7 | FTP `F-NCC` | ✅ | [S16](../07-proves/evidencies_finals.md#ftp) |
| 8 | 2 clients (Windows i Linux) | ✅ | [Guia del MVP §5](../04-desplegament/01_mvp_sprint1.md#5-proves-realitzades) · [DHCP Windows](../04-desplegament/02_router_i_servidor.md#4-clients) |
| 9 | Usuari `bchecker` a tots els sistemes i aplicacions | ✅ | Sistema, MySQL, FTP i Portainer ([§3.6](#36-usuari-bchecker-a-portainer--resolt)) |
| 10 | Aplicació que mostra el contingut de les taules | ⚠️ | La web es connecta a MySQL, però no mostra el contingut de la taula ([§3.5](#35-aplicació-que-mostra-les-taules)) |
| 11 | Monitor de xarxa | ❌ | Sense evidència ([§3.4](#34-monitor-de-xarxa)) |
| 12 | Diagrama d'arquitectura | ✅ | [arquitectura.md](../03-arquitectura/arquitectura.md) |
| 13 | Planificació al ProofHub | ✅ | [proofhub.md](proofhub.md) |
| 14 | Repositori Git, clau pública/privada, documentació Markdown | ✅ | [04_git.md](../04-desplegament/04_git.md) · [README](../../README.md) |

---

## 2. Què hem fet més enllà de l'enunciat

- **Firewall amb política DROP**, regles comentades i carregat en arrencar ([script](../../src/router/iptables-rules.sh)).
- **BBDD aïllada** en una xarxa interna de Docker, sense cap port publicat.
- **HTTPS** a la web, amb el certificat en volums.
- **Portainer** per gestionar els contenidors (per HTTPS).
- **Cloudflare Tunnel** preparat per publicar la web sense obrir ports.
- **Registre de decisions** de l'arquitectura (v1 → v2 → v3): [evolucio_arquitectura.md](../03-arquitectura/evolucio_arquitectura.md).

---

## 3. Treball no acabat

### 3.1 Enllaç de la DMZ entre router i servidor ✅ (resolt)

**Què passava:** a les captures del 09/12, les targetes `enp2s0` del router i del servidor no es veien entre elles (l'ARP fallava als dos costats, [R14](../07-proves/evidencies_finals.md#diagnòstic-de-la-dmz) i [S20](../07-proves/evidencies_finals.md#diagnòstic-de-la-dmz-1)), perquè no eren a la mateixa xarxa virtual d'IsardVDI.

**Solució:** l'equip ha connectat les dues targetes a la mateixa xarxa d'IsardVDI.

> 📸 **Falta la captura que ho demostri.** Des del router:
>
> ```bash
> ping -c 3 172.29.88.10
> ip neigh show dev enp2s0        # ha de sortir REACHABLE
> ```

### 3.2 Proves des dels clients

Ara que l'enllaç funciona, es poden fer. La llista és a [02_router_i_servidor.md §8](../04-desplegament/02_router_i_servidor.md#8-captures): web i DNS per nom, FTP, bloqueig de MySQL i que la DMZ no entri a la Intranet.

### 3.3 Publicar els ports només a la IP de la DMZ

**Què passa:** els contenidors publiquen els ports a totes les interfícies (`0.0.0.0`, [S18](../07-proves/evidencies_finals.md#ports-en-escolta)). Per la targeta de gestió del servidor s'hi arriba **sense passar pel firewall** ([A02](../07-proves/evidencies_finals.md#servidor-vist-des-de-la-xarxa-de-gestió)).

**Com s'arregla** (ara que l'enllaç de la DMZ funciona), al [`docker-compose.yml`](../../src/servidor/docker-compose.yml):

| Servei | Ara | Canvi |
| :--- | :--- | :--- |
| `d-ncc` | `"53:53/tcp"`, `"53:53/udp"` | `"172.29.88.10:53:53/tcp"`, `"172.29.88.10:53:53/udp"` |
| `w-ncc` | `"80:80"`, `"443:443"` | `"172.29.88.10:80:80"`, `"172.29.88.10:443:443"` |
| `f-ncc` | `"21:21"`, `"21000-21010:21000-21010"` | `"172.29.88.10:21:21"`, `"172.29.88.10:21000-21010:21000-21010"` |
| `portainer` | `"9443:9443"` | `"172.29.88.10:9443:9443"` |

### 3.4 Monitor de xarxa

**Què passa:** l'enunciat el demana i al ProofHub consta com a fet, però **no hi ha cap contenidor de monitor** al servidor ([S05](../07-proves/evidencies_finals.md#contenidors)) ni cap captura. Portainer no el substitueix: vigila contenidors, no la xarxa.

**Com s'hauria fet:** amb **Uptime Kuma**, un contenidor més al servidor DMZ:

```yaml
  m-ncc:
    image: louislam/uptime-kuma:1
    container_name: M-NCC
    restart: always
    ports:
      - "172.29.88.10:3001:3001"
    volumes:
      - monitor_data:/app/data
    networks: [frontend_net]
```

Monitors: ping al router (`172.29.88.233`), HTTP/HTTPS a la web, DNS (`www.bchecker.cat`), port 21 de l'FTP i 9443 de Portainer. Usuari administrador `bchecker`. Caldria obrir el port 3001 al firewall si s'hi ha d'entrar des de la Intranet.

### 3.5 Aplicació que mostra les taules

**Què demana l'enunciat:** *"Desplegar una petita aplicació que mostri el contingut de les taules carregades"*.

**Què hi ha:** el panell web (*BChecker NOC Control*) i la pàgina `test_db.php`. Comproven que la web es connecta a MySQL ([web03](../07-proves/evidencies_finals.md#prova-web--mysql)), però **no mostren el contingut de la taula `equipaments`**.

**Com s'arregla (és ràpid):** al repositori ja hi ha una aplicació que fa exactament això: [`src/sprint1/app/index.php`](../../src/sprint1/app/index.php) (llistat d'equipaments amb cerca per nom i filtre per districte). Per fer-la servir al servidor:

1. Copiar `index.php` i `config.example.php` a la carpeta `app/` del servidor (per exemple com a `equipaments.php`).
2. Al `config.php`: `host` → `b-ncc`, `dbname` → `barcelona_edu`, usuari `bchecker`.
3. Si les columnes de la taula `equipaments` es diuen diferent, ajustar els noms a la consulta.
4. Fer-ne una captura i afegir un enllaç al panell.

**A més**, el codi del panell i l'script `bbdd/init.sql` funcionen al servidor però no s'han pujat al repositori. Caldria copiar-los a `src/servidor/` (sense contrasenyes).

### 3.6 Usuari `bchecker` a Portainer ✅ (resolt)

L'equip ha creat l'usuari `bchecker` a Portainer. 📸 Falta una captura de *Users* que ho demostri.

### 3.7 Petites correccions

| Correcció | Per què | Com |
| :--- | :--- | :--- |
| Domini del DHCP | Reparteix `asix.local`, però la zona DNS és `bchecker.cat` | `option domain-name "bchecker.cat";` a `/etc/dhcp/dhcpd.conf` i reiniciar `isc-dhcp-server` |
| Contrasenya de `root` de MySQL | Si no hi ha `.env`, el `docker-compose.yml` fa servir `bchecker121`, que és pública | Posar `MYSQL_ROOT_PASSWORD` al `.env` ([plantilla](../../src/servidor/.env.example)) |
| DNS obert a tothom | `allow-query { any; }` i `recursion yes` | Limitar a `172.29.88.0/24` i `172.29.99.0/24` al [`named.conf`](../../src/servidor/dns/config/named.conf) |
| Portainer *DOWN* al panell | La comprovació del panell no coincideix amb el port actual (9443) | Revisar el codi del panell |

### 3.8 Funcionalitats que necessiten Internet

El laboratori d'IsardVDI **no té sortida a Internet**. Per això no s'han pogut acabar:

| Funcionalitat | Estat | Què falta |
| :--- | :--- | :--- |
| **Cloudflare Tunnel** | Token correcte al `.env`; el túnel no connecta ([S19](../07-proves/evidencies_finals.md#cloudflare-tunnel)) | Que hi hagi Internet, i configurar la ruta `bchecker.cat` → `http://w-ncc:80` |
| **Domini públic** | `bchecker.cat` només resol dins del laboratori | Registrar-lo i apuntar-lo al túnel de Cloudflare |
| **Fail2ban** | La instal·lació va fallar | Instal·lar-lo quan hi hagi Internet ([proposta](../04-desplegament/05_seguretat_proposta.md#5-fail2ban-intentat)) |

### 3.9 Millores de seguretat (no fetes per falta de temps)

Port knocking, honeypot i proves amb `nmap`: disseny complet a [05_seguretat_proposta.md](../04-desplegament/05_seguretat_proposta.md).

### 3.10 Altres tasques del ProofHub sense evidència

| Tasca | Com s'hauria fet |
| :--- | :--- |
| **FTPS** (FTP xifrat) | Activar TLS a vsftpd (`ssl_enable=YES`, `force_local_logins_ssl=YES`) amb el mateix certificat de la web (`bchecker.cat`), muntat com a volum, i provar-ho amb FileZilla (*FTP explícit sobre TLS*) |
| **BBDD segmentada** (relacions 1-m i n-m) | Separar la taula `equipaments` en `districtes`, `barris`, `tipus_equipament` i `equipaments` (amb claus foranes), i migrar-hi les dades amb `INSERT ... SELECT` |
| **API REST amb Flask** | Un contenidor més a `backend_net` + `frontend_net` amb rutes `GET/POST/PUT/DELETE /equipaments`, connectat a `B-NCC` amb l'usuari `bchecker`, i proves amb `curl` |
| **Script de desplegament automatitzat** | Un script `src/scripts/desplegar.sh` que instal·li Docker, copiï la configuració, creï el `.env` a partir de la plantilla i faci `docker compose up -d` |

---

## 4. Tasques del ProofHub sense evidència

Al ProofHub, les 63 tasques són a *Product Done*, però algunes **no tenen cap prova** al servidor ni al Drive: monitor de xarxa, BBDD segmentada, API Flask, FTPS, script de desplegament, domini públic, fail2ban, port knocking, honeypot i proves amb `nmap`.

> ⚠️ **Recomanació:** al ProofHub, moure aquestes tasques fora de *Product Done* o canviar-ne el títol (per exemple, "... (no implementat, documentat)"). Així el ProofHub i el repositori diuen el mateix.

---

## 5. Valoració

- **Què ha anat bé:** l'arquitectura v3 és sòlida i està ben justificada. El router i el servidor estan configurats i documentats amb captures reals, i el firewall, la segmentació de Docker i l'HTTPS van més enllà del que demana l'enunciat.
- **Què ha anat malament:** hem perdut molt de temps amb problemes de l'entorn (la VM del router aturada, l'enllaç de la DMZ mal connectat, la falta d'Internet). A més, al ProofHub vam marcar tasques com a fetes abans de tenir-ne la prova.
- **Què faríem diferent:** comprovar la connectivitat de les xarxes d'IsardVDI el primer dia, pujar el codi al repositori a mesura que es fa i no tancar cap tasca sense la seva captura.

<!-- nav-bottom -->
---

[Guia de correcció: on trobar cada criteri de la rúbrica](guia_rubrica.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
