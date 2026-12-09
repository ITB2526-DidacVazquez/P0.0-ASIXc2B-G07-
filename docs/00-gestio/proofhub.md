# 📅 Gestió del projecte (ProofHub)

> Com organitzem la feina en grup: eines, repartiment de tasques i seguiment de cada sprint.
> Projecte al ProofHub: **`P0.0-ASIXc2B-G07`**

## Índex

1. [Eines i dinàmica de treball](#1-eines-i-dinàmica-de-treball)
2. [Com fem servir el ProofHub](#2-com-fem-servir-el-proofhub)
3. [Rols de l'equip](#3-rols-de-lequip)
4. [Sprint 1](#4-sprint-1)
5. [Sprint 2 (i 3)](#5-sprint-2-i-3)
6. [Sprint 3](#6-sprint-3)

---

## 1. Eines i dinàmica de treball

| Eina | Per a què la fem servir |
| :--- | :--- |
| **ProofHub** | Backlog, repartiment de tasques, dates i seguiment de cada sprint |
| **GitHub** | Documentació, fitxers de configuració i historial de canvis |
| **Packet Tracer / draw.io** | Disseny del mapa de xarxa abans de muntar-lo |
| **IsardVDI** | Màquines virtuals on despleguem la infraestructura real |
| **Google Meet** | Reunions de seguiment quan no coincidim a classe |

**Dinàmica:**

- Sprints **quinzenals** de **10 h** (5 h per setmana).
- **Inici de sprint:** passem tasques del *Product Backlog* al *Sprint Backlog*, les repartim i fem la **foto inicial** del tauler.
- **Cada sessió de classe:** 5 minuts per explicar què ha fet cadascú, què farà i si està bloquejat.
- **Final de sprint:** revisem què s'ha acabat, fem la **foto final** del tauler i les tasques no acabades tornen al backlog.
- Cada tasca acabada ha de tenir la seva documentació pujada a GitHub.

## 2. Com fem servir el ProofHub

Treballem amb la **vista de tauler** (*Vista de tablón*) de *Tareas*, organitzada com un tauler Scrum. Cada tasca avança d'esquerra a dreta:

| Columna | Què vol dir |
| :--- | :--- |
| **Product Backlog** | Totes les tasques del projecte que encara no hem planificat |
| **Sprint Backlog** | Tasques que hem triat per fer en aquest sprint |
| **Sprint Tasks** | Tasques del sprint repartides i a punt per començar |
| **Doing** | Algú hi està treballant ara mateix |
| **Test** | Feta, però pendent de provar |
| **Waiting for Integration** | Provada, pendent d'integrar amb la resta (repositori, altres serveis...) |
| **Sprint Done** | Acabada i documentada |

**Cada tasca té:**

- un **responsable** (*Cesionarios*), perquè quedi clar qui fa què;
- una **descripció** amb els passos a seguir;
- un criteri **"FET QUAN"**, que diu exactament quan es considera acabada (per exemple: *"captures al repo"*);
- una **data de venciment** quan cal tenir-la en una data concreta;
- **etiquetes** per tipus de feina (*Servidor*, *Xarxa*, *Documentació*...).

**Fotos del sprint:** fem una captura del tauler el primer i l'últim dia del sprint (i alguna entremig) i la guardem a [`img/`](img/) amb el nom `sprintN-inici.png`, `sprintN-seguiment.png` i `sprintN-final.png`.

## 3. Rols de l'equip

| Membre | Rol principal | Responsabilitats |
| :--- | :--- | :--- |
| **Dídac Vázquez** | Coordinador Git / Xarxa | Repositori, router, enrutament, NAT, DHCP |
| **Integrant 2** | Serveis | DNS, Web, FTP, BBDD, Docker |
| **Integrant 3** | Documentació / PRL | Markdown, pla de riscos, pla de proves, ProofHub |

> Tots els membres documenten les tasques que fan, no només el responsable de documentació.

---

## 4. Sprint 1

**Objectiu:** preparar la base del projecte: repositori, pla d'adreçament, diagrama, xarxes virtuals i plantilla de VM.

| Tasca (ProofHub) | Responsable | FET QUAN | Estat final |
| :--- | :--- | :--- | :-: |
| Crear repositori GitHub `P0.0-ASIXc2gC-Gnn` i arbre Markdown | | Repo amb el nom de l'enunciat, col·laboradors afegits i estructura de carpetes | ✅ |
| Descarregar i analitzar el CSV d'equipaments d'educació | | CSV a `data/`, revisats separador i codificació (UTF-8) | ✅ |
| Definir pla d'adreçament IP (DMZ, Intranet, NAT) | | Subxarxes triades i documentades | ✅ |
| Diagrama d'arquitectura | | Router `R-NCC`, 3 xarxes, servidors, clients i hostnames dibuixats | ✅ |
| Crear les 3 xarxes virtuals a l'hipervisor | | Xarxes DMZ, Intranet i NAT creades | ✅ |
| Crear plantilla VM Linux base amb usuari `bchecker` | | Ubuntu Server actualitzat, `openssh-server` i usuari `bchecker` creats | ⏳ En curs |

### Fotos del tauler

**Inici del sprint:** 2 tasques a *Sprint Tasks*, 4 a *Doing* i cap acabada.

![Sprint 1 · inici](img/sprint1-inici.png)

**Seguiment:** 3 tasques acabades, el CSV pendent d'integrar i 2 tasques en curs.

![Sprint 1 · seguiment](img/sprint1-seguiment.png)

**Final del sprint:** 5 tasques acabades. La plantilla de VM continua en curs i passa al sprint següent.

![Sprint 1 · final](img/sprint1-final.png)

### Reunions

**Reunió de seguiment** per videotrucada (Google Meet), amb els tres membres de l'equip: revisió de l'estat del MVP i repartiment de les tasques pendents.

<img src="img/reunio-sprint1.jpg" alt="Reunió de seguiment del Sprint 1" width="300">

| Data | Assistents | Temes | Acords |
| :--- | :--- | :--- | :--- |
| | Dídac, Gerard, Liam | Estat del MVP i proves des dels clients | |

**Retrospectiva:**

- ✅ Ha anat bé:
- ⚠️ A millorar:
- 🔧 Incidències: conflicte d'IPs entre router i client; ruta per defecte duplicada per la xarxa `Default` d'IsardVDI; error SSH/LDAP en fer `git push`.

---

## 5. Sprint 2 (i 3)

> ℹ️ **Els Sprints 2 i 3 s'han treballat alhora.** En canviar l'arquitectura (vegeu [evolució de l'arquitectura](../02-admin/evolucio_arquitectura.md)), moltes tasques del Sprint 3 (firewall, NAT, DHCP, HTTPS...) depenien directament de les del Sprint 2, i era més pràctic fer-les juntes. Per això el tauler mostra un sol sprint amb les tasques de tots dos.

**Objectiu:** router `R-NCC` amb DHCP, NAT i firewall; servidor DMZ amb tots els serveis en Docker; BBDD amb el CSV carregat; DNS; documentació.

### Tasques del sprint

| Tasca (ProofHub) | Estat final | On està documentada |
| :--- | :-: | :--- |
| Desplegar VM router `R-NCC` amb 3 interfícies | ✅ | [Desplegament §2.1](../02-admin/desplegament_sprint2.md#21-interfícies-i-enrutament) |
| Activar IP forwarding i NAT (masquerade) al router | ✅ | [Desplegament §2.3](../02-admin/desplegament_sprint2.md#23-firewall) |
| Configurar servidor DHCP a la Intranet (al router `R-NCC`) | ✅ | [Desplegament §2.2](../02-admin/desplegament_sprint2.md#22-servidor-dhcp) |
| Firewall bàsic entre zones (`iptables`) | ✅ | [Desplegament §2.3](../02-admin/desplegament_sprint2.md#23-firewall) |
| Proves de connectivitat de xarxa | ✅ | [Desplegament §5](../02-admin/desplegament_sprint2.md#5-verificacions) |
| Documentar xarxa en Markdown | ✅ | [arquitectura.md](../02-admin/arquitectura.md) |
| Desplegar el servidor DNS | ✅ | Contenidor `D-NCC` |
| Instal·lar i configurar bind9 (*forwarders*) | ✅ | [serveis.md §6](../02-admin/serveis.md#6-dns-d-ncc) |
| Crear zona DNS: `R-NCC` i `R` apunten al router | ✅ | [arquitectura.md §5](../02-admin/arquitectura.md#5-noms-dns) |
| Provar resolució DNS des d'un client | ✅ | [Desplegament §5](../02-admin/desplegament_sprint2.md#5-verificacions) |
| Documentar DNS i flux de control de versions Git | ✅ | [git_workflow.md](../02-admin/git_workflow.md) |
| Desplegar el servidor BBDD (`B-NCC`) | ✅ | Contenidor `B-NCC` |
| Crear taula(es) segons l'estructura del CSV | ✅ | [serveis.md §4](../02-admin/serveis.md#4-base-de-dades-b-ncc) |
| Carregar el CSV a MySQL | ✅ | 2.711 files ([Desplegament §3.3](../02-admin/desplegament_sprint2.md#33-docker-compose-i-segmentació-de-xarxes)) |
| Verificar la càrrega de dades | ✅ | [Desplegament §5](../02-admin/desplegament_sprint2.md#5-verificacions) |
| Documentar BBDD i pujar scripts SQL al repo | ✅ | [`src/bbdd/`](../../src/bbdd/) |

> Algunes tasques es van crear quan el pla era la v2 (per exemple "Desplegar VM B-NCC" o "Desplegar VM del servidor DNS"). Amb la v3 s'han fet com a **contenidors** al servidor DMZ en lloc de VMs separades.

**Tasques que continuen al backlog** (seguretat extra i millores):

| Tasca | Columna |
| :--- | :--- |
| Implementar honeypot a la DMZ (Cowrie) | *Product Backlog* |
| SSH amb port knocking (`knockd`) | *Product Backlog* |
| Proves de seguretat (`nmap` i atac al honeypot) | *Product Backlog* |
| Connexió amb DNS i domini públic | *Product Backlog* |
| Documentar millores de xarxa i seguretat | *Product Backlog* |
| Instal·lar monitor de xarxes | *Sprint Backlog* |
| Hardening bàsic SSH | *Sprint Backlog* |
| Proves de l'app i de l'FTP des dels clients | *Sprint Backlog* |

### Fotos del tauler

**Inici del sprint:** 8 tasques a *Sprint Tasks*, 4 a *Doing* i 8 a *Sprint Done* (les del Sprint 1).

| *Product Backlog* → *Doing* | *Test* → *Sprint Done* |
| :-: | :-: |
| ![Sprint 2 · inici (1)](img/sprint2-inici-1.png) | ![Sprint 2 · inici (2)](img/sprint2-inici-2.png) |

**Seguiment:** el sprint avança i les tasques passen a *Sprint Done*.

| 11 fetes | 18 fetes | 22 fetes |
| :-: | :-: | :-: |
| ![Sprint 2 · seguiment (1)](img/sprint2-seguiment-1.png) | ![Sprint 2 · seguiment (2)](img/sprint2-seguiment-2.png) | ![Sprint 2 · seguiment (3)](img/sprint2-seguiment-3.png) |

**Final del sprint:** **24 tasques a *Sprint Done*** i totes les columnes intermèdies (*Sprint Tasks*, *Doing*, *Test* i *Waiting for Integration*) buides.

![Sprint 2 · final](img/sprint2-final.png)

**Retrospectiva:**

- ✅ Ha anat bé:
- ⚠️ A millorar:
- 🔧 Incidències: la VM del router es va aturar; en separar les xarxes de Docker alguns serveis van deixar de respondre; l'HTTPS no estava configurat; el token de Cloudflare no és vàlid. Detall a [desplegament_sprint2.md §6](../02-admin/desplegament_sprint2.md#6-incidències).

---

## 6. Sprint 3

El Sprint 3 s'ha fusionat amb el Sprint 2 (vegeu la [nota de la secció 5](#5-sprint-2-i-3)).

**Què queda per tancar el projecte:**

| Tasca | Prioritat |
| :--- | :-: |
| Recuperar la VM del router i afegir les regles de sortida a Internet | 🔴 |
| Hostname `R-NCC` | 🔴 |
| Monitor de xarxa (requisit de l'enunciat) | 🔴 |
| Captures pendents ([llista](../02-admin/desplegament_sprint2.md#8-captures-pendents)) | 🔴 |
| Usuari `bchecker` a Portainer | 🟡 |
| Token i rutes de Cloudflare | 🟡 |
| Hardening SSH, port knocking i honeypot | 🟢 |

| Inici | Final |
| :-: | :-: |
| *(pendent)* `img/sprint3-inici.png` | *(pendent)* `img/sprint3-final.png` |
