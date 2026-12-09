# 🔄 Evolució de l'arquitectura

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 🗺️ [Arquitectura](README.md)  
> ⬅️ [Arquitectura de la infraestructura (v3)](arquitectura.md) · [Guia de Desplegament de la Infraestructura i MVP (Sprint 1)](../04-desplegament/01_mvp_sprint1.md) ➡️
<!-- /nav-top -->

> Registre de les decisions d'arquitectura que hem pres al llarg del projecte: **què** vam fer a cada versió, **per què** la vam canviar i **què en conservem**.
> La infraestructura ha anat canviant segons el que hem après i les necessitats reals del projecte. Per això no esborrem les versions anteriors: les guardem i expliquem el canvi.

## Índex

1. [Resum de les versions](#1-resum-de-les-versions)
2. [v1 · MVP (Sprint 1)](#2-v1--mvp-sprint-1)
3. [v2 · Disseny amb tres servidors (Sprint 1)](#3-v2--disseny-amb-tres-servidors-sprint-1)
4. [v3 · Router + servidor DMZ amb Docker (Sprints 2 i 3)](#4-v3--router--servidor-dmz-amb-docker-sprints-2-i-3)
5. [Comparativa](#5-comparativa)
6. [Què conservem de cada versió](#6-què-conservem-de-cada-versió)
7. [Què hem après](#7-què-hem-après)

---

## 1. Resum de les versions

```mermaid
flowchart LR
    V1["<b>v1 · MVP</b><br/>Sprint 1<br/>1 VM fa de router<br/>i de servidor"]
    V2["<b>v2 · Disseny</b><br/>Sprint 1<br/>Router + 3 servidors<br/>+ xarxa BBDD aïllada"]
    V3["<b>v3 · Actual</b><br/>Sprints 2-3<br/>Router + 1 servidor DMZ<br/>amb xarxes Docker"]
    V1 -->|"Validar que els serveis<br/>funcionen"| V2
    V2 -->|"Simplificar sense<br/>perdre seguretat"| V3
```

| Versió | Quan | Què és | Estat | Document |
| :-: | :--- | :--- | :--- | :--- |
| **v1** | Sprint 1 | MVP: una sola VM fa de router i té tots els serveis en Docker | ✅ Desplegada i provada | [Guia del MVP](../04-desplegament/01_mvp_sprint1.md) |
| **v2** | Sprint 1 | Disseny a Packet Tracer: router, servidor DMZ, servidor Intranet i BBDD en una xarxa aïllada | 📐 Només dissenyada | [Arquitectura v2 (històric)](historic/arquitectura_v2_sprint1.md) |
| **v3** | Sprints 2-3 | Router separat (DHCP, firewall, NAT) i **un sol servidor DMZ** amb tots els serveis en Docker | ✅ Desplegada | [Arquitectura actual](arquitectura.md) · [Desplegament](../04-desplegament/02_router_i_servidor.md) |

---

## 2. v1 · MVP (Sprint 1)

```text
              Internet
                 │ enp1s0 (NAT)
   ┌─────────────┴──────────────┐
   │ VM Router / Servidor        │
   │ Docker: Web, DNS, MySQL, FTP│
   └──────┬──────────────┬───────┘
   enp2s0 │              │ enp3s0
   DMZ 172.29.88.10   Intranet 172.29.99.233
                         │
                Client-Lin · Client-Win
```

**Què vam fer:** una sola VM Ubuntu amb tres targetes (NAT, DMZ i Intranet) que feia de **router** i, alhora, executava tots els serveis en contenidors Docker (Web, DNS, MySQL i FTP).

**Per què:** al Sprint 1 volíem tenir **alguna cosa funcionant ràpid** per validar que els serveis arrencaven i que els clients hi arribaven. Era un prototip.

**Per què el vam canviar:**

- La DMZ només existia de nom: el router i els serveis eren la mateixa màquina. Si algú atacava la web, ja era dins del router.
- No complia l'enunciat, que demana un router `R-NCC` separat.
- No hi havia firewall entre xarxes.

---

## 3. v2 · Disseny amb tres servidors (Sprint 1)

![Mapa v2](img/arquitectura_xarxa_v2.png)

**Què vam fer:** el disseny "ideal" a Packet Tracer:

- Router `R-NCC` amb DHCP.
- Servidor `Dockers-DMZ` (Web, FTP, SSH).
- Servidor `Docker-B-NCC` (MySQL) en una **xarxa aïllada** (`Switch-BBD`) penjada només del servidor web.
- Servidor `Dockers-Intranet` (DNS i monitor).

**Per què:** separar cada funció en un servidor diferent és el que es faria en una empresa. La justificació completa (per què la BBDD aïllada, per què el DNS a la Intranet...) és a l'[arquitectura v2](historic/arquitectura_v2_sprint1.md#7-justificació-de-les-decisions).

**Per què el vam canviar:**

| Problema | Explicació |
| :--- | :--- |
| **Massa màquines** | 4 VMs de servidor/router + 2 clients. A IsardVDI cada VM consumeix recursos i temps d'arrencada, i les VMs se'ns aturaven sovint. |
| **Massa feina de manteniment** | Per a 10 h per sprint, configurar i mantenir 4 servidors (netplan, usuaris, Docker, actualitzacions...) ens deixava poc temps per a la resta. |
| **Excepció al firewall** | Amb el DNS a la Intranet, calia obrir el port 53 de la DMZ cap a la Intranet. Era l'única excepció a la regla "la DMZ no entra a la Intranet". |
| **Docker ja ofereix l'aïllament** | La xarxa aïllada de la BBDD es pot fer amb una xarxa interna de Docker (`internal: true`), sense una VM ni un switch més. |

---

## 4. v3 · Router + servidor DMZ amb Docker (Sprints 2 i 3)

![Mapa v3](img/arquitectura_xarxa_v3.png)

**Què hem fet:** dues màquines de servei en lloc de quatre:

| Màquina | Funció |
| :--- | :--- |
| **`R-NCC`** (router) | Enrutament entre xarxes, **NAT**, **DHCP** per a la Intranet i **firewall** (`iptables`) |
| **`S-NCC`** (servidor DMZ) | **Tots els serveis** amb Docker Compose: Web (`W-NCC`), BBDD (`B-NCC`), FTP (`F-NCC`), DNS (`D-NCC`), Portainer (`P-NCC`) i Cloudflare Tunnel (`C-NCC`) |

**Per què aquest canvi és pràctic** (la comparació completa de les alternatives és a [arquitectura.md §7.0](arquitectura.md#70-per-què-aquesta-composició-i-no-una-altra))**:**

1. **La separació que importa es manté.** El router és una màquina diferent dels serveis i aplica les seves normes. La Intranet pot anar a la DMZ, però la DMZ no pot entrar a la Intranet. Si ataquen la web, es queden a la DMZ.
2. **El firewall està on ha d'estar.** Al router, Docker no hi interfereix (Docker se salta `ufw` quan publica ports en un servidor).
3. **Les regles són més simples.** Amb el DNS a la DMZ, són els clients els que pregunten cap a la DMZ, que ja està permès. **Desapareix l'única excepció** DMZ → Intranet que tenia la v2.
4. **La BBDD continua aïllada**, ara amb una xarxa interna de Docker (`backend_net`, `internal: true`): només la web hi pot parlar i MySQL no publica cap port. És el mateix que feia el `Switch-BBD` de la v2, sense gastar una VM.
5. **Menys màquines:** 2 VMs de servei + 2 clients, en lloc de 4 + 2. Menys recursos a IsardVDI i menys coses que es poden espatllar.
6. **Un sol `docker-compose.yml`:** tota la configuració dels serveis en un fitxer, fàcil de versionar i de refer.
7. **Compleix l'enunciat:** hi ha el router `R-NCC` amb les tres xarxes, i els serveis conserven els seus noms (`W-NCC`, `B-NCC`, `F-NCC`) com a contenidors.

**Què perdem (i ho acceptem):**

- **Si cau el servidor DMZ, cauen tots els serveis.** A la v2 una fallada només afectava un servidor. Per a un projecte de classe ho acceptem; en una empresa hi hauria redundància.
- **El DNS ja no és "intern".** Ara és a la DMZ, més exposat. Ho compensem perquè el firewall del router només deixa arribar-hi des de la Intranet.

**Afegits nous a la v3:**

| Afegit | Per què |
| :--- | :--- |
| **Portainer** (`P-NCC`) | Gestionar els contenidors des d'una web, sense haver d'entrar per SSH per a cada canvi |
| **Cloudflare Tunnel** (`C-NCC`) | Poder publicar la web a Internet amb un domini (`bchecker.cat`) **sense obrir ports** al router: el túnel és una connexió de sortida |
| **HTTPS** a la web | Xifrar el trànsit web (de moment amb un certificat autofirmat) |

Detall de la configuració: [02_router_i_servidor.md](../04-desplegament/02_router_i_servidor.md).

---

## 5. Comparativa

| | v1 · MVP | v2 · Disseny | v3 · Actual |
| :--- | :-: | :-: | :-: |
| Màquines de servei | 1 | 4 | **2** |
| Router separat dels serveis | ❌ | ✅ | ✅ |
| Firewall entre xarxes | ❌ | ✅ (dissenyat) | ✅ (`iptables` al router) |
| DHCP | ❌ (IP fixa) | ✅ (al router) | ✅ (`isc-dhcp-server` al router) |
| BBDD aïllada | ❌ (port 3306 obert) | ✅ (xarxa i VM pròpies) | ✅ (xarxa interna de Docker) |
| Trànsit DMZ → Intranet | Sense control | Només DNS (port 53) | **Cap** |
| Gestió web dels contenidors | ❌ | ❌ | ✅ (Portainer) |
| Publicació a Internet | ❌ | ❌ | ⏳ (Cloudflare Tunnel, pendent del token) |
| Esforç de manteniment | Baix | Alt | Mitjà |

---

## 6. Què conservem de cada versió

| De la... | Conservem | On és |
| :--- | :--- | :--- |
| **v1** | La guia de creació de VMs, netplan, instal·lació de Docker, les incidències del Sprint 1 i les proves amb captures | [Guia del MVP](../04-desplegament/01_mvp_sprint1.md) |
| **v2** | El diagrama de Packet Tracer, la taula d'adreçament i tota la justificació original | [Arquitectura v2 (històric)](historic/arquitectura_v2_sprint1.md) · [diagrama](img/arquitectura_xarxa_v2.png) |
| **v2** | La idea de **la BBDD aïllada**, ara amb xarxes Docker | [arquitectura.md §7.4](arquitectura.md#74-la-base-de-dades-en-una-xarxa-a-part) |
| **v2** | El **DHCP al router** i el **firewall al router** | [arquitectura.md](arquitectura.md) |
| **v2** | Els fitxers de configuració del Sprint 1 (perfils, inicialització de MySQL, zona DNS, aplicació PHP), ara a `src/sprint1/`, com a base | [03_serveis.md](../04-desplegament/03_serveis.md) · [`src/sprint1/`](../../src/sprint1/) |

---

## 7. Què hem après

- **Començar amb un MVP va ser bona idea:** vam descobrir aviat els problemes reals (conflicte d'IPs, port 53 ocupat, rutes duplicades) abans de complicar l'arquitectura.
- **El disseny ideal no sempre és el millor per al projecte:** la v2 era més "professional", però massa pesada per al temps i els recursos que tenim. La v3 manté les mateixes garanties de seguretat amb la meitat de màquines.
- **Docker no és només per desplegar:** les seves xarxes internes ens permeten aïllar serveis sense afegir màquines.
- **Documentar els canvis és tan important com fer-los:** el projecte evoluciona amb les nostres necessitats, i aquest registre explica per què és com és.

<!-- nav-bottom -->
---

⬅️ [Arquitectura de la infraestructura (v3)](arquitectura.md) · [Guia de Desplegament de la Infraestructura i MVP (Sprint 1)](../04-desplegament/01_mvp_sprint1.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
