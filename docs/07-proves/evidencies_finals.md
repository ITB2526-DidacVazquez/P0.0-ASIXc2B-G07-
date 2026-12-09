# 📸 Evidències finals (09/12)

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · ✅ [Proves](README.md)  
> ⬅️ [Pla de proves](pla_de_proves.md)
<!-- /nav-top -->

> Captures reals de terminal i de navegador de la configuració i el funcionament de la infraestructura, fetes el 09/12 per l'equip. Són la prova del que es descriu a [02_router_i_servidor.md](../04-desplegament/02_router_i_servidor.md).
>
> Les sortides de text completes són a la carpeta de documentació del Drive de l'equip. Les contrasenyes i el token de Cloudflare no surten a cap captura.

## Índex

1. [Resum](#1-resum)
2. [Router `R-NCC`](#2-router-r-ncc)
3. [Servidor DMZ `S-NCC`](#3-servidor-dmz-s-ncc)
4. [Aplicació web](#4-aplicació-web)
5. [Proves des de la xarxa de gestió](#5-proves-des-de-la-xarxa-de-gestió)

---

## 1. Resum

| Comprovació | Resultat | Captura |
| :--- | :-: | :--- |
| Hostname del router `R-NCC` i del servidor `S-NCC` | ✅ | [R01](#identificació-del-sistema) · [S01](#identificació-del-sistema-1) |
| Firewall DROP, permanent, sense regles duplicades | ✅ | [R05](#firewall--taula-filter) · [R08](#firewall-en-arrencar) |
| NAT només per la WAN | ✅ | [R06](#firewall--nat) |
| DHCP a la Intranet | ✅ | [R09](#servidor-dhcp) |
| 6 contenidors en marxa, BBDD a la xarxa interna | ✅ | [S05](#contenidors) · [S07](#xarxes-docker) |
| DNS `bchecker.cat` amb `r` i `r-ncc` | ✅ | [S12](#resolució-dns) |
| MySQL amb 2.711 files i `root` només local | ✅ | [S13](#mysql) |
| Web HTTP/HTTPS, connexió a MySQL i Portainer | ✅ | [S14](#web-i-bbdd) · [Web](#4-aplicació-web) |
| FTP amb `bchecker` | ✅ | [S16](#ftp) |
| El firewall del router bloqueja des de fora | ✅ | [A01](#router-vist-des-de-la-xarxa-de-gestió) |
| Enllaç de la DMZ entre router i servidor | ❌ a les captures · ✅ arreglat després | [R14](#diagnòstic-de-la-dmz) · [S20](#diagnòstic-de-la-dmz-1) |
| Cloudflare Tunnel | ❌ Sense Internet | [S19](#cloudflare-tunnel) |
| Serveis accessibles per la targeta de gestió (sense firewall) | ⚠️ | [A02](#servidor-vist-des-de-la-xarxa-de-gestió) |

---

## 2. Router `R-NCC`

#### Identificació del sistema

`hostnamectl`: hostname **`R-NCC`**, Ubuntu 24.04 LTS a KVM.

![Identificació del sistema](img/final/r01_sistema.png)

#### Interfícies, rutes i veïns

`enp1s0` gestió (DHCP), `enp2s0` DMZ `172.29.88.233`, `enp3s0` Intranet `172.29.99.233`. L'ARP cap a `172.29.88.10` surt `FAILED`: és l'enllaç de la DMZ trencat.

![Interfícies, rutes i veïns](img/final/r02_xarxa.png)

#### Netplan

Configuració persistent de les tres interfícies.

![Netplan](img/final/r03_netplan.png)

#### Enrutament IPv4

`net.ipv4.ip_forward = 1`, també a `/etc/sysctl.conf`.

![Enrutament IPv4](img/final/r04_forwarding.png)

#### Firewall · taula filter

Polítiques `INPUT`/`FORWARD` DROP i totes les regles carregades.

![Firewall · taula filter](img/final/r05_firewall_filter.png)

#### Firewall · NAT

Un sol `MASQUERADE`, per `enp1s0`.

![Firewall · NAT](img/final/r06_firewall_nat.png)

#### Script del firewall (1/3)

`/etc/iptables-rules.sh`, comentat per blocs.

![Script del firewall (1/3)](img/final/r07_script_1.png)

#### Script del firewall (2/3)

![Script del firewall (2/3)](img/final/r07_script_2.png)

#### Script del firewall (3/3)

![Script del firewall (3/3)](img/final/r07_script_3.png)

#### Firewall en arrencar

`iptables-rules.service` *enabled* i *active*; `netfilter-persistent` *disabled* per no duplicar regles.

![Firewall en arrencar](img/final/r08_servei.png)

#### Servidor DHCP

`isc-dhcp-server` actiu: rang `.100-.200`, gateway `.233`, DNS `172.29.88.10`.

![Servidor DHCP](img/final/r09_dhcp.png)

#### Còpia de les regles

`/etc/iptables/rules.v4` idèntic a les regles actives.

![Còpia de les regles](img/final/r10_persistencia.png)

#### Ports del router (1/2)

Només SSH (22) escolta a l'exterior.

![Ports del router (1/2)](img/final/r11_serveis_1.png)

#### Serveis del router (2/2)

![Serveis del router (2/2)](img/final/r11_serveis_2.png)

#### Comptadors de FORWARD

Regles numerades. Els comptadors a 0 es deuen a l'enllaç de la DMZ trencat.

![Comptadors de FORWARD](img/final/r12_comptadors_forward.png)

#### Comptadors d'INPUT

SSH des de la xarxa de gestió amb tràfic.

![Comptadors d'INPUT](img/final/r13_comptadors_input.png)

#### Diagnòstic de la DMZ

Enllaç actiu però sense resposta de `172.29.88.10` (100 % de pèrdua).

![Diagnòstic de la DMZ](img/final/r14_enllac_dmz.png)

---

## 3. Servidor DMZ `S-NCC`

#### Identificació del sistema

Hostname **`S-NCC`**, Ubuntu 24.04.4 LTS.

![Identificació del sistema](img/final/s01_sistema.png)

#### Interfícies i rutes

`enp2s0` `172.29.88.10` amb ruta per defecte cap al router; xarxes de Docker.

![Interfícies i rutes](img/final/s02_xarxa.png)

#### Netplan

IP fixa, gateway `172.29.88.233` i DNS `172.29.88.10`.

![Netplan](img/final/s03_netplan.png)

#### DNS del servidor

`resolvectl`: el servidor fa servir el seu propi DNS.

![DNS del servidor](img/final/s04_dns_host.png)

#### Contenidors

Els 6 contenidors en marxa. MySQL sense ports publicats.

![Contenidors](img/final/s05_docker_ps.png)

#### Imatges Docker

![Imatges Docker](img/final/s06_docker_images.png)

#### Xarxes Docker

`proyecto-p00_frontend_net` i `proyecto-p00_backend_net`.

![Xarxes Docker](img/final/s07_docker_xarxes.png)

#### docker-compose.yml (1/4)

El fitxer és a [`src/servidor/docker-compose.yml`](../../src/servidor/docker-compose.yml).

![docker-compose.yml (1/4)](img/final/s08_compose_1.png)

#### docker-compose.yml (2/4)

![docker-compose.yml (2/4)](img/final/s08_compose_2.png)

#### docker-compose.yml (3/4)

![docker-compose.yml (3/4)](img/final/s08_compose_3.png)

#### docker-compose.yml (4/4)

![docker-compose.yml (4/4)](img/final/s08_compose_4.png)

#### Nginx

`nginx -t` correcte i `zz-default-ssl.conf` muntat com a volum.

![Nginx](img/final/s09_nginx.png)

#### Certificat HTTPS

Certificat autofirmat `CN=bchecker.cat`, clau privada amb permisos `600`.

![Certificat HTTPS](img/final/s10_ssl.png)

#### Zona DNS (1/2)

Zona `bchecker.cat` amb `r` i `r-ncc` → `172.29.99.233`.

![Zona DNS (1/2)](img/final/s11_zona_dns_1.png)

#### Zona DNS (2/2)

`named.conf`.

![Zona DNS (2/2)](img/final/s11_zona_dns_2.png)

#### Resolució DNS

`www`, `r` i `r-ncc` resolen correctament.

![Resolució DNS](img/final/s12_dig.png)

#### MySQL

Usuaris `bchecker@%` i `root@localhost`; taula `equipaments` amb **2.711 files**.

![MySQL](img/final/s13_mysql.png)

#### Web i BBDD

HTTP `200`, HTTPS `200`, Portainer `200` i `test_db.php` → *Conexión Establecida*.

![Web i BBDD](img/final/s14_web.png)

#### Contingut de la web

Panell *BChecker NOC Control*.

![Contingut de la web](img/final/s15_web_html.png)

#### FTP

Login de `bchecker` correcte (`230 Login successful`).

![FTP](img/final/s16_ftp.png)

#### Recursos

Disc, memòria i consum de cada contenidor.

![Recursos](img/final/s17_recursos.png)

#### Ports en escolta

Els ports publicats escolten a `0.0.0.0` (totes les interfícies).

![Ports en escolta](img/final/s18_ports.png)

#### Cloudflare Tunnel

Token al `.env` (amagat). El túnel no connecta perquè no hi ha Internet.

![Cloudflare Tunnel](img/final/s19_cloudflare.png)

#### Diagnòstic de la DMZ

L'ARP cap al router (`172.29.88.233`) queda `INCOMPLETE`.

![Diagnòstic de la DMZ](img/final/s20_enllac_dmz.png)

---

## 4. Aplicació web

#### Panell per HTTP

![Panell per HTTP](img/final/web01_panel_http.png)

#### Panell per HTTPS

![Panell per HTTPS](img/final/web02_panel_https.png)

#### Prova web → MySQL

La web es connecta a `B-NCC` amb l'usuari `bchecker`.

![Prova web → MySQL](img/final/web03_test_mysql.png)

#### Portainer per HTTPS (9443)

![Portainer per HTTPS (9443)](img/final/web04_portainer.png)

> ⚠️ El panell marca Portainer com a *DOWN*, però Portainer respon correctament pel 9443 ([S14](#web-i-bbdd), [web04](#portainer-per-https-9443)). Cal revisar la comprovació que fa el panell (probablement encara fa servir el port antic, el 9000).

---

## 5. Proves des de la xarxa de gestió

Proves fetes des d'un equip connectat per VPN a la xarxa de gestió d'IsardVDI (fora de la DMZ i de la Intranet).

#### Router vist des de la xarxa de gestió

Només el 22 obert; 80, 443, 3306, 53 i 67 filtrats: el firewall funciona.

![Router vist des de la xarxa de gestió](img/final/a01_router_des_de_gestio.png)

#### Servidor vist des de la xarxa de gestió

22, 80, 443, 21, 53 i 9443 oberts: per la targeta de gestió **no es passa pel firewall del router**.

![Servidor vist des de la xarxa de gestió](img/final/a02_servidor_des_de_gestio.png)

#### Web des de la xarxa de gestió

HTTP, HTTPS i Portainer responen `200`.

![Web des de la xarxa de gestió](img/final/a03_http_des_de_gestio.png)

<!-- nav-bottom -->
---

⬅️ [Pla de proves](pla_de_proves.md) · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
