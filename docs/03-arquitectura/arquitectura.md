# 🗺️ Arquitectura de la infraestructura (v3)

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 🗺️ [Arquitectura](README.md)  
> ⬅️ [Estudi previ i justificació tecnològica](../02-analisi/estudi_previ.md) · [Evolució de l'arquitectura](evolucio_arquitectura.md) ➡️
<!-- /nav-top -->

> Mapa de xarxa, adreçament IP, rol de cada equip i **justificació de les decisions** de l'arquitectura actual.
>
> - Com hem arribat fins aquí (v1 → v2 → v3): [evolucio_arquitectura.md](evolucio_arquitectura.md)
> - Disseny anterior (v2, Sprint 1): [historic/arquitectura_v2_sprint1.md](historic/arquitectura_v2_sprint1.md)
> - Configuració desplegada: [02_router_i_servidor.md](../04-desplegament/02_router_i_servidor.md)

## Índex

1. [Mapa de xarxa](#1-mapa-de-xarxa)
2. [Xarxes](#2-xarxes)
3. [Inventari d'equips](#3-inventari-dequips)
4. [Taula d'adreçament IP](#4-taula-dadreçament-ip)
5. [Noms DNS](#5-noms-dns)
6. [Fluxos de trànsit permesos](#6-fluxos-de-trànsit-permesos)
7. [Justificació de les decisions](#7-justificació-de-les-decisions)
8. [Esquema per al diagrama de Packet Tracer](#8-esquema-per-al-diagrama-de-packet-tracer)
9. [Pendents](#9-pendents)

---

## 1. Mapa de xarxa

![Mapa de xarxa v3](img/arquitectura_xarxa_v3.png)

> Font editable: [`arquitectura_xarxa_v3.svg`](img/arquitectura_xarxa_v3.svg). Versió detallada, amb les xarxes Docker i les regles del firewall: [`arquitectura_xarxa_v3_detall.png`](img/arquitectura_xarxa_v3_detall.png). El diagrama anterior (v2) es conserva a [`arquitectura_xarxa_v2.png`](img/arquitectura_xarxa_v2.png).

<details>
<summary>Versió esquemàtica (Mermaid)</summary>

```mermaid
flowchart TB
    INET((Internet))
    CF(("Cloudflare"))
    INET ---|"NAT · DHCP"| R

    R["<b>R-NCC</b> · Router<br/>Enrutament · NAT · DHCP · Firewall"]

    subgraph DMZ["DMZ · 172.29.88.0/24"]
        S["<b>S-NCC</b> · Servidor DMZ · 172.29.88.10<br/>Docker Compose"]
        subgraph FRONT["frontend_net"]
            W["W-NCC · Web :80/:443"]
            F["F-NCC · FTP :21"]
            D["D-NCC · DNS :53"]
            P["P-NCC · Portainer :9443"]
            C["C-NCC · Cloudflare Tunnel"]
        end
        subgraph BACK["backend_net (internal)"]
            B["B-NCC · MySQL"]
        end
        S --- FRONT
        W --- B
    end

    subgraph LAN["Intranet · 172.29.99.0/24"]
        PC["Client Windows · DHCP"]
        LAP["Client Linux · DHCP"]
    end

    R ---|"enp2s0 · 172.29.88.233"| S
    R ---|"enp3s0 · 172.29.99.233"| LAN
    C -.->|"túnel de sortida"| CF
```

</details>

## 2. Xarxes

| Xarxa | Subxarxa | Porta d'enllaç | Què hi ha | Qui hi pot entrar |
| :--- | :--- | :--- | :--- | :--- |
| **NAT / WAN** | DHCP d'IsardVDI (`Default`) | — | Sortida a Internet del router | — |
| **DMZ** | `172.29.88.0/24` | `172.29.88.233` (R-NCC) | Servidor `S-NCC` amb tots els serveis | La Intranet, només pels ports dels serveis |
| **Intranet** | `172.29.99.0/24` | `172.29.99.233` (R-NCC) | Clients Windows i Linux | Ningú de fora |
| **`frontend_net`** | Xarxa Docker (bridge) | — | Contenidors amb ports publicats | El que arriba al servidor pels ports publicats |
| **`backend_net`** | Xarxa Docker **interna** | Cap | MySQL (`B-NCC`) | **Només** el contenidor web (`W-NCC`) |

## 3. Inventari d'equips

### Màquines virtuals

| Hostname | SO | Interfícies | Funció |
| :--- | :--- | :--- | :--- |
| **`R-NCC`** | Ubuntu Server 24.04 | `enp1s0` NAT · `enp2s0` DMZ · `enp3s0` Intranet | Router, NAT, DHCP, firewall, SSH |
| **`S-NCC`** | Ubuntu Server 24.04 | `enp1s0` gestió (IsardVDI) · `enp2s0` DMZ | Servidor DMZ amb Docker |
| Client Windows | Windows 10/11 | `Ethernet` Intranet | Client (DHCP) |
| Client Linux | Ubuntu 24.04 Desktop | `enp1s0` Intranet | Client (DHCP o IP fixa) |

### Contenidors del servidor DMZ (`S-NCC`)

| Contenidor | Servei | Imatge | Xarxes | Ports publicats |
| :--- | :--- | :--- | :--- | :--- |
| `W-NCC` | Web (Nginx + PHP) | `richarvey/nginx-php-fpm` | `frontend_net` + `backend_net` | 80, 443 |
| `B-NCC` | MySQL 8.0 (BBDD `barcelona_edu`) | `mysql:8.0` | `backend_net` | **Cap** |
| `F-NCC` | FTP | `delfer/alpine-ftp-server` | `frontend_net` | 21, 21000-21010 |
| `D-NCC` | DNS (BIND9) | `internetsystemsconsortium/bind9:9.18` | `frontend_net` | 53/tcp, 53/udp |
| `P-NCC` | Portainer (gestió de contenidors) | `portainer/portainer-ce` | `frontend_net` | 9443 (HTTPS) |
| `C-NCC` | Cloudflare Tunnel | `cloudflare/cloudflared` | `frontend_net` | Cap (connexió de sortida) |

## 4. Taula d'adreçament IP

| Equip | Interfície | Adreça IP | Porta d'enllaç | DNS |
| :--- | :--- | :--- | :--- | :--- |
| `R-NCC` | `enp1s0` (NAT) | DHCP | DHCP | DHCP |
| | `enp2s0` (DMZ) | `172.29.88.233/24` | — | — |
| | `enp3s0` (Intranet) | `172.29.99.233/24` | — | — |
| `S-NCC` | `enp1s0` (gestió IsardVDI) | DHCP | — | — |
| | `enp2s0` (DMZ) | `172.29.88.10/24` | `172.29.88.233` | `172.29.88.10` |
| Client Windows | `Ethernet` | DHCP (ex.: `172.29.99.101`) | `172.29.99.233` | `172.29.88.10` |
| Client Linux | `enp1s0` | DHCP o `172.29.99.11` | `172.29.99.233` | `172.29.88.10` |

**Rang DHCP de la Intranet** (servidor `isc-dhcp-server` a `R-NCC`):

| Paràmetre | Valor |
| :--- | :--- |
| Rang | `172.29.99.100` – `172.29.99.200` |
| Porta d'enllaç | `172.29.99.233` |
| DNS | `172.29.88.10`, `8.8.8.8` |
| Domini | `asix.local` ⚠️ (la zona DNS és `bchecker.cat`; vegeu §9) |
| Durada de la concessió | 600 s (màxim 7200 s) |

## 5. Noms DNS

Servidor DNS: `D-NCC` (`172.29.88.10`).

| Nom | Valor | Estat |
| :--- | :--- | :-: |
| `bchecker.cat` | `172.29.88.10` | ✅ Verificat |
| `www.bchecker.cat` | `172.29.88.10` | ✅ Verificat |
| `r.bchecker.cat` · `r-ncc.bchecker.cat` | `172.29.99.233` (router) | ✅ Verificat (exigit per l'enunciat) |

## 6. Fluxos de trànsit permesos

Firewall `iptables` a `R-NCC` (script `/etc/iptables-rules.sh`, carregat en arrencar), amb **política per defecte DROP**: tot el que no està permès explícitament es bloqueja. Detall a [02_router_i_servidor.md §2.4](../04-desplegament/02_router_i_servidor.md#24-firewall-definitiu-2511).

**Trànsit que travessa el router (`FORWARD`):**

| Origen | Destí | Port | Permès | Per què |
| :--- | :--- | :--- | :-: | :--- |
| Qualsevol | Qualsevol | Connexions ja establertes | ✅ | Respostes de connexions permeses |
| Intranet | DMZ | 53/udp, 53/tcp | ✅ | Resolució DNS |
| Intranet | DMZ | 80, 443/tcp | ✅ | Web (HTTP i HTTPS) |
| Intranet | DMZ | 21, 21000-21010/tcp | ✅ | FTP (control i mode passiu) |
| Intranet | Internet | Tots | ✅ | Navegar i actualitzar els equips (per NAT) |
| DMZ | Internet | Tots | ✅ | Actualitzacions del servidor i túnel de Cloudflare |
| DMZ | Intranet | Tots | ❌ | Si ataquen un servei, no poden saltar a la Intranet |
| Internet | Intranet / DMZ | Tots | ❌ | Ningú de fora pot entrar a les xarxes internes |
| Intranet | DMZ | 3306 (MySQL), 9443 (Portainer) | ❌ | La BBDD no és accessible; Portainer només s'administra des del servidor |

**Trànsit cap al mateix router (`INPUT`):**

| Origen | Port | Permès | Per què |
| :--- | :--- | :-: | :--- |
| Intranet | 22/tcp (SSH) | ✅ | Administrar el router |
| Xarxa de gestió (`enp1s0`) | 22/tcp (SSH) | ✅ | Administrar el router en remot des d'IsardVDI |
| Intranet | 67/udp (DHCP) | ✅ | Que els clients rebin IP |
| Qualsevol | ICMP (ping) | ✅ | Diagnòstic de xarxa |
| Qualsevol altre | Tots | ❌ | El router no ofereix res més |

**NAT:** només `MASQUERADE` per `enp1s0`. Tot el que surt cap a Internet ho fa amb la IP del router.

> ⚠️ El laboratori d'IsardVDI no dona sortida a Internet, així que les regles de sortida estan preparades però no es poden comprovar contra Internet real.

## 7. Justificació de les decisions

Aquí expliquem **per què** la infraestructura és així. Som estudiants, i moltes decisions les hem pres pensant en què és més fàcil d'entendre, de mantenir i de defensar, no només en què és "el més professional". Els canvis respecte a versions anteriors s'expliquen a [evolucio_arquitectura.md](evolucio_arquitectura.md).

### 7.0 Per què aquesta composició i no una altra

Abans de decidir la v3 vam comparar quatre maneres de muntar la infraestructura. Les vam valorar amb criteris objectius:

| Criteri | A · Tot en 1 VM (v1) | B · Router + 3 servidors (v2) | C · Router + 2 servidors (DMZ i Intranet) | **D · Router + 1 servidor DMZ (v3)** |
| :--- | :-: | :-: | :-: | :-: |
| Compleix l'enunciat (router `R-NCC` amb 3 xarxes) | ❌ | ✅ | ✅ | ✅ |
| Separació real DMZ / Intranet | ❌ | ✅ | ✅ | ✅ |
| BBDD aïllada | ❌ | ✅ | ✅ (xarxa Docker) | ✅ (xarxa Docker) |
| Trànsit DMZ → Intranet necessari | — | Sí (DNS) | Sí (DNS) | **No** |
| Màquines de servei | 1 | 4 | 3 | **2** |
| Recursos a IsardVDI | Baix | Molt alt | Alt | **Mitjà** |
| Punts de fallada | 1 (tot) | Molts, però independents | 3 | 2 |
| Temps de manteniment (10 h/sprint) | Baix | Molt alt | Alt | **Mitjà** |

**Arguments que ens van fer triar la D:**

1. **La seguretat la dona el router, no el nombre de servidors.** El que protegeix la Intranet és que tot el trànsit passi per un firewall amb política DROP. Això ho tenen B, C i D per igual. Afegir més servidors no fa la xarxa més segura si les regles del router són les mateixes.
2. **Menys regles = menys errors.** La D és l'única opció on la DMZ no necessita connectar-se a res de la Intranet. Cada excepció al firewall és un forat que es pot configurar malament; amb la D en tenim zero.
3. **Defensa en profunditat dins el servidor.** Encara que tots els serveis siguin a la mateixa màquina, cada un és en el seu contenidor, i la BBDD és en una xarxa interna sense sortida. Si ataquen la web, l'atacant no té accés directe a MySQL per la xarxa ni pot sortir de la DMZ.
4. **Mínim privilegi.** Cada flux permès té un motiu (els ports de cada servei). Tot el que no cal, es bloqueja: el 3306 i el 9443 no són accessibles des de la Intranet.
5. **Recursos i temps limitats.** Amb sprints de 10 h i VMs que s'aturen, mantenir 4 servidors (opció B) ens deixava sense temps per configurar bé els serveis. La D redueix a la meitat la feina de manteniment sense perdre cap de les garanties anteriors.
6. **És reproduïble.** Tot el servidor és un `docker-compose.yml`: si la VM es perd, es refà en minuts.

**El que acceptem a canvi:** si el servidor DMZ cau, cauen tots els serveis. En una empresa ho resoldríem amb un segon servidor (alta disponibilitat), però per a aquest projecte el cost no compensa.

### 7.1 Tres xarxes separades (DMZ, Intranet i NAT)

- A la **DMZ** hi ha els serveis que ha de poder fer servir la gent: web, FTP i DNS. Són els més exposats i, per tant, els que tenen més risc de ser atacats.
- A la **Intranet** hi ha els usuaris. Si algú ataca un servei de la DMZ, el router no el deixa passar cap a la Intranet.
- La xarxa **NAT** és la sortida a Internet. Amb NAT tots els equips surten amb una sola IP i des de fora no es veuen les adreces internes.

### 7.2 Un router separat que fa d'enrutador, DHCP, NAT i firewall

El router `R-NCC` és l'únic equip que toca totes les xarxes, i per això és qui decideix què passa d'una a l'altra.

- **Està separat dels serveis:** si ataquen la web, l'atacant no controla el router ni les seves normes. Al MVP (v1) eren la mateixa màquina, i això no tenia sentit.
- **El firewall al router** controla tot el trànsit entre xarxes en un sol lloc. Si el poséssim al servidor, Docker se'l saltaria: quan Docker publica un port, afegeix les seves pròpies regles per davant de `ufw`.
- **El DHCP al router** perquè és l'equip que ja és a la Intranet i és la porta d'enllaç dels clients.
- **Inconvenient:** si cau el router, cau tota la xarxa. Ens va passar durant el Sprint 2 (la VM es va aturar). En una empresa hi hauria un segon router.

### 7.3 Un sol servidor per a tots els serveis

Tots els serveis són al servidor `S-NCC`, cadascun en el seu contenidor.

- **Menys màquines per mantenir:** 2 VMs de servei en lloc de les 4 que teníem dissenyades (v2). Amb 10 h per sprint, ens permet dedicar el temps a configurar bé els serveis en lloc de mantenir servidors.
- **Cada servei continua aïllat** dins el seu contenidor, amb la seva configuració i els seus volums.
- **Tot en un sol `docker-compose.yml`:** es pot refer tot el servidor en minuts.
- **Inconvenient:** si cau el servidor, cauen tots els serveis. Ho acceptem per a un projecte de classe.

### 7.4 La base de dades en una xarxa a part

La BBDD és el que més hem de protegir: hi ha totes les dades. Per això és en una **xarxa interna de Docker** (`backend_net`, amb `internal: true`):

- **Només la web hi pot parlar.** El contenidor `W-NCC` és l'únic que és a les dues xarxes (`frontend_net` i `backend_net`).
- **MySQL no publica cap port.** El port 3306 no és accessible ni des de la Intranet, ni des de la DMZ, ni des del mateix servidor per la xarxa.
- **La xarxa interna no té sortida:** encara que algú entrés a MySQL, no podria connectar enlloc.

És la mateixa idea que el `Switch-BBD` del disseny v2 (una xarxa que només penja del servidor web), però feta amb Docker, sense gastar una VM.

> 💡 **Què vam aprendre:** al principi pensàvem que tenir la BBDD a la Intranet faria la web més lenta i ens obligaria a xifrar les dades. En realitat, el motiu de pes és la **seguretat**: no volem cap connexió que vagi de la DMZ cap a la Intranet.

### 7.5 El DNS a la DMZ

A la v2 el DNS era a la Intranet. Ara és a la DMZ, al servidor `S-NCC`:

- **Desapareix l'única excepció del firewall.** Abans, els servidors de la DMZ havien de preguntar al DNS de la Intranet, i calia obrir el port 53 de la DMZ cap a la Intranet. Ara són els clients els que pregunten cap a la DMZ, que ja està permès.
- **Un sol lloc per a tots els serveis.**
- **Inconvenient:** el DNS queda més exposat. Ho compensem perquè només s'hi pot arribar des de la Intranet (el firewall bloqueja la resta).

### 7.6 IP fixa per als servidors, DHCP per als clients

- Els **servidors i el router** tenen IP fixa perquè els altres equips i el DNS els han de trobar sempre a la mateixa adreça.
- Els **clients** reben la IP per DHCP (`.100` – `.200`). Si afegim un equip nou, funciona sense configurar res a mà.
- El DHCP reparteix dos DNS: el nostre (`172.29.88.10`) i un de públic (`8.8.8.8`) per si el nostre cau.

### 7.7 Serveis en contenidors Docker

- Tota la configuració queda en fitxers que podem guardar a GitHub. Si el servidor es trenca, el refem en minuts.
- Cada servei està aïllat dels altres: si un falla, no afecta la resta.
- Les **xarxes de Docker** ens permeten separar serveis (com la BBDD) sense afegir màquines.
- **Inconvenient:** hem hagut d'aprendre Docker, i alguns problemes són més difícils de diagnosticar (per exemple, en separar les xarxes, alguns serveis van deixar de respondre fins que els vam moure a `frontend_net`).

### 7.8 Portainer per gestionar els contenidors

- Ens permet veure l'estat dels contenidors, els registres (*logs*) i reiniciar serveis des del navegador, sense entrar per SSH.
- **Risc:** Portainer té accés al `docker.sock`, és a dir, control total del servidor. Per això **no és accessible des de la Intranet** (el firewall no deixa passar el port 9443) i només es publica per HTTPS i cal protegir-lo amb un usuari i una contrasenya forts.

### 7.9 Cloudflare Tunnel per publicar la web

- Permet que la web sigui accessible des d'Internet amb un domini (`bchecker.cat`) **sense obrir cap port al router**: el túnel és una connexió que surt del servidor cap a Cloudflare.
- Si no el féssim així, hauríem d'obrir els ports 80 i 443 del router cap a Internet, i qualsevol podria atacar directament la nostra xarxa.
- **Estat:** el túnel està creat, però encara cal posar-hi el token correcte i configurar-ne les rutes.

### 7.10 HTTPS a la web

- El trànsit entre els clients i la web va xifrat (TLS 1.2 i 1.3).
- De moment fem servir un **certificat autofirmat**, que el navegador marca com a "no segur" però xifra igualment. Quan la web es publiqui amb el túnel de Cloudflare, el certificat el posarà Cloudflare i serà vàlid.

### 7.11 La targeta de gestió del servidor DMZ

El servidor `S-NCC` té una segona targeta (`enp1s0`) a la xarxa d'IsardVDI, que fem servir per administrar-lo per SSH.

- **Risc:** Docker publica els ports a totes les targetes, i per aquesta xarxa s'hi pot arribar **sense passar pel firewall del router**.
- **Solució prevista:** publicar els ports només a la IP de la DMZ (`"172.29.88.10:80:80"`, etc.), de manera que els serveis només siguin accessibles a través del router.

## 8. Esquema per al diagrama de Packet Tracer

El diagrama de la [secció 1](#1-mapa-de-xarxa) ja representa la v3. Si el voleu refer també a Packet Tracer, aquest és l'esquema:

```text
                         ☁ Internet
                             │
                 Xarxa NAT (Default IsardVDI)
                             │ enp1s0 · DHCP
          ┌──────────────────┴───────────────────┐
          │  R-NCC · Router                       │
          │  Enrutament · NAT · DHCP · Firewall   │
          │  SSH (Intranet i gestió)              │
          └───────┬───────────────────────┬───────┘
     enp2s0 · 172.29.88.233/24     enp3s0 · 172.29.99.233/24
        (xarxa DMZ 172.29.88.0/24)   (xarxa Intranet 172.29.99.0/24)
                  │                   ┌─────────┴─────────┐
                  │                   │                   │
   ┌──────────────┴───────────────┐ Client Win          Client Linux
   │ S-NCC · 172.29.88.10/24       │  DHCP      DHCP
   │ gw 172.29.88.233 · DNS .88.10 │  gw .233 · DNS 172.29.88.10
   │ ─ W-NCC  Web    :80/:443      │
   │ ─ F-NCC  FTP    :21           │
   │ ─ D-NCC  DNS    :53           │
   │ ─ P-NCC  Portainer :9443      │
   │ ─ B-NCC  MySQL (backend_net)  │
   │ ─ C-NCC  Cloudflare Tunnel ───┼ ┈ ┈ ▶ ☁ Cloudflare (sortint)
   └───────────────────────────────┘
```

Indicacions per a Packet Tracer:

- **Equips:** router 2911 (`R-NCC`), 1 Server-PT (`S-NCC`), 1 PC-PT (Windows) i 1 Laptop-PT (Linux), i el núvol (Cloud-PT) per a Internet.
- **Switches:** al nostre projecte **no n'hi ha**. A IsardVDI cada xarxa (DMZ i Intranet) és una xarxa virtual a la qual es connecten directament les targetes de les VMs. Si a Packet Tracer cal connectar els dos clients a la mateixa xarxa, el switch només serveix per simular aquesta xarxa virtual.
- **Contenidors:** no existeixen com a equip a Packet Tracer. Poseu-los en una **nota de text** al costat del servidor, com fèieu a la v2.
- **Elimineu respecte a la v2:** `Switch-BBD`, `Docker-B-NCC` i `Dockers-Intranet`.
- **Router:** feu servir les IPs `172.29.88.233` i `172.29.99.233` (no `.1`).
- **Cloudflare:** un segon núvol amb una línia **discontínua** des del servidor, indicant que és una connexió de **sortida**.
- Deseu la captura com a `docs/03-arquitectura/img/arquitectura_xarxa_v3_packettracer.png` i el fitxer `.pkt` a `docs/03-arquitectura/img/`.

## 9. Pendents

Fet a 25/11: hostname `R-NCC`, regles de sortida a Internet, firewall permanent, registres DNS `R` i `R-NCC`, DNS del servidor al Netplan, HTTPS persistent, Portainer per HTTPS i eliminació de `root@%` a MySQL. Detall a [02_router_i_servidor.md](../04-desplegament/02_router_i_servidor.md#1-estat-general).

| # | Pendent | Per què importa |
| :-: | :--- | :--- |
| 1 | ✅ ~~Connectar les targetes `enp2s0` del router i del servidor a la mateixa xarxa DMZ~~ | Resolt per l'equip (falta la captura) |
| 2 | Proves des dels clients (web, DNS, FTP) | Demostrar que el firewall i els serveis funcionen de punta a punta |
| 3 | Publicar els ports de Docker només a `172.29.88.10` | Evitar que s'hi arribi per la targeta de gestió sense passar pel router (§7.11). Ja es pot fer: l'enllaç de la DMZ funciona |
| 4 | ✅ ~~Usuari `bchecker` a Portainer~~ | Resolt per l'equip (falta la captura) |
| 5 | Ruta del túnel de Cloudflare | El token ja és correcte, però el laboratori no té Internet |
| 5b | Domini del DHCP: `asix.local` → `bchecker.cat` | Els clients reben el sufix `asix.local`, però la zona DNS és `bchecker.cat`: els noms curts (`r`, `r-ncc`) no es resoldrien |
| 6 | **Monitor de xarxa** | L'enunciat el demana i no està desplegat ([com s'hauria fet](../01-gestio/estat_final.md#34-monitor-de-xarxa)) |
| 7 | *(Opcional)* Diagrama de la v3 també a Packet Tracer | Vegeu §8 |

<!-- nav-bottom -->
---

⬅️ [Estudi previ i justificació tecnològica](../02-analisi/estudi_previ.md) · [Evolució de l'arquitectura](evolucio_arquitectura.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
