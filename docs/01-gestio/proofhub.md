# 📅 Gestió del projecte (ProofHub)

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 📅 [Gestió](README.md)  
> ⬅️ [Resum dels sprints](sprints.md) · [Estudi previ i justificació tecnològica](../02-analisi/estudi_previ.md) ➡️
<!-- /nav-top -->

> 🏃 Resum de cada sprint en una sola pàgina: [sprints.md](sprints.md).
>
> Com organitzem la feina en grup: eines, repartiment de tasques i seguiment de cada sprint.
> Projecte al ProofHub: **`P0.0-ASIXc2B-G07`**

## Índex

1. [Eines i dinàmica de treball](#1-eines-i-dinàmica-de-treball)
2. [Com fem servir el ProofHub](#2-com-fem-servir-el-proofhub)
3. [Rols de l'equip](#3-rols-de-lequip)
4. [Sprint 1](#4-sprint-1)
5. [Sprint 2](#5-sprint-2)
6. [Sprint 3](#6-sprint-3)
7. [On és la documentació de cada tasca](#7-on-és-la-documentació-de-cada-tasca)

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

## 5. Sprint 2

> ℹ️ En canviar l'arquitectura (vegeu [evolució de l'arquitectura](../03-arquitectura/evolucio_arquitectura.md)), el Sprint 2 va **avançar tasques previstes per al Sprint 3** (firewall, NAT, DHCP...), perquè depenien directament de les del router.

**Objectiu:** router `R-NCC` amb DHCP, NAT i firewall; servidor DMZ amb tots els serveis en Docker; BBDD amb el CSV carregat; DNS; documentació.

### Tasques del sprint

| Tasca (ProofHub) | Estat final | On està documentada |
| :--- | :-: | :--- |
| Desplegar VM router `R-NCC` amb 3 interfícies | ✅ | [Desplegament §2.1](../04-desplegament/02_router_i_servidor.md#21-interfícies-i-enrutament) |
| Activar IP forwarding i NAT (masquerade) al router | ✅ | [Desplegament §2.3](../04-desplegament/02_router_i_servidor.md#23-firewall) |
| Configurar servidor DHCP a la Intranet (al router `R-NCC`) | ✅ | [Desplegament §2.2](../04-desplegament/02_router_i_servidor.md#22-servidor-dhcp) |
| Firewall bàsic entre zones (`iptables`) | ✅ | [Desplegament §2.3](../04-desplegament/02_router_i_servidor.md#23-firewall) |
| Proves de connectivitat de xarxa | ✅ | [Desplegament §5](../04-desplegament/02_router_i_servidor.md#5-verificacions) |
| Documentar xarxa en Markdown | ✅ | [arquitectura.md](../03-arquitectura/arquitectura.md) |
| Desplegar el servidor DNS | ✅ | Contenidor `D-NCC` |
| Instal·lar i configurar bind9 (*forwarders*) | ✅ | [03_serveis.md §6](../04-desplegament/03_serveis.md#6-dns-d-ncc) |
| Crear zona DNS: `R-NCC` i `R` apunten al router | ✅ | [arquitectura.md §5](../03-arquitectura/arquitectura.md#5-noms-dns) |
| Provar resolució DNS des d'un client | ✅ | [Desplegament §5](../04-desplegament/02_router_i_servidor.md#5-verificacions) |
| Documentar DNS i flux de control de versions Git | ✅ | [04_git.md](../04-desplegament/04_git.md) |
| Desplegar el servidor BBDD (`B-NCC`) | ✅ | Contenidor `B-NCC` |
| Crear taula(es) segons l'estructura del CSV | ✅ | [03_serveis.md §4](../04-desplegament/03_serveis.md#4-base-de-dades-b-ncc) |
| Carregar el CSV a MySQL | ✅ | 2.711 files ([Desplegament §3.3](../04-desplegament/02_router_i_servidor.md#33-docker-compose-i-segmentació-de-xarxes)) |
| Verificar la càrrega de dades | ✅ | [Desplegament §5](../04-desplegament/02_router_i_servidor.md#5-verificacions) |
| Documentar BBDD i pujar scripts SQL al repo | ✅ | [`src/sprint1/bbdd/`](../../src/sprint1/bbdd/) (versió del Sprint 1; l'`init.sql` real no s'ha pujat) |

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

**Tancament del sprint:** les tasques del Sprint 3 ja repartides (15 a *Sprint Backlog*, 16 a *Sprint Tasks* i 8 a *Doing*) i el *Product Backlog* buit.

![Sprint 2 · traspàs al Sprint 3](img/sprint2-final-traspas.png)

**Retrospectiva:**

- ✅ Ha anat bé:
- ⚠️ A millorar:
- 🔧 Incidències: la VM del router es va aturar; en separar les xarxes de Docker alguns serveis van deixar de respondre; l'HTTPS no estava configurat; el token de Cloudflare no és vàlid. Detall a [02_router_i_servidor.md §6](../04-desplegament/02_router_i_servidor.md#6-incidències).

---

## 6. Sprint 3

**Objectiu:** clients per DHCP, aplicació web, SSH, FTP, monitor de xarxa, firewall ajustat als serveis reals i, a la segona part, les millores de seguretat, la BBDD segmentada i l'API.

### Tasques del sprint

**Infraestructura, serveis i aplicació**

| Tasca (ProofHub) | Estat final |
| :--- | :-: |
| Desplegar PC client Windows (DHCP) | ✅ |
| Desplegar PC client Linux (DHCP) | ✅ |
| Reserves DHCP per als servidors | ✅ |
| Revisar usuari `bchecker` al router i equips de xarxa | ✅ |
| Ajustar el firewall per als serveis reals | ✅ |
| Instal·lar monitor de xarxes (Netdata o Zabbix lite) | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Desplegar el servidor web `W-NCC` | ✅ |
| Instal·lar servidor web i entorn d'execució | ✅ |
| Crear app web que mostra la taula carregada | ✅ |
| Connectar l'app amb `B-NCC` usant `bchecker` | ✅ |
| Millores visuals bàsiques (paginació i estil) | ✅ |
| Proves de l'app des dels clients Windows i Linux | ✅ |
| Pujar el codi de l'app al repositori | ✅ |
| Desplegar el servidor SSH (servidor d'accés) | ✅ |
| Hardening bàsic SSH | ✅ |
| Clau pública/privada servidor → GitHub | ✅ |
| Procés de pujada a producció amb Git | ✅ |
| Desplegar el servidor FTP `F-NCC` amb vsftpd | ✅ |
| Proves FTP des dels clients Windows i Linux | ✅ |
| Proves de connectivitat des dels clients | ✅ |
| Documentar servidor web i app | ✅ |
| Documentar SSH i FTP | ✅ |
| Actualitzar la documentació de xarxa | ✅ |
| Completar l'arbre de documentació Markdown | ✅ |

**Seguretat, BBDD i API** (segona part del sprint)

> 📐 Per falta de temps, el port knocking, el honeypot i les proves amb `nmap` **no es van implementar**. Es documenten com a proposta a [05_seguretat_proposta.md](../04-desplegament/05_seguretat_proposta.md).

| Tasca (ProofHub) | Estat final |
| :--- | :-: |
| Certificats HTTPS per al servidor web | ✅ |
| Certificats i domini públic per a FTP (FTPS) | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Connexió amb DNS i domini públic | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Fail2ban per a SSH | ⚠️ Intentat (sense Internet) · [proposta](../04-desplegament/05_seguretat_proposta.md#5-fail2ban-intentat) |
| SSH amb port knocking (`knockd`) | 📐 Només proposta · [disseny](../04-desplegament/05_seguretat_proposta.md#2-port-knocking-per-a-ssh-al-router) |
| Implementar honeypot a la DMZ (Cowrie) | 📐 Només proposta · [disseny](../04-desplegament/05_seguretat_proposta.md#3-honeypot-ssh-a-la-dmz-cowrie) |
| Proves de seguretat (`nmap` i atac al honeypot) | 📐 Només proposta · [pla de proves](../04-desplegament/05_seguretat_proposta.md#4-proves-de-seguretat-amb-nmap) |
| Segmentar la BBDD (relacions 1-m i n-m) | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Migrar les dades a l'esquema segmentat | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| API REST CRUD amb Python-Flask | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Proves de l'API (curl/Postman) | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Script de desplegament automatitzat | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Documentar BBDD segmentada i API | ⚠️ Sense evidència · [estat final](estat_final.md#3-treball-no-acabat) |
| Documentar millores de xarxa i seguretat | ✅ |
| Revisió final de documentació i diagrama | ✅ |

> ⚠️ Al tauler, totes aquestes tasques són a *Product Done*, però les marcades amb ⚠️ o 📐 no tenen prova al servidor ni al Drive. Detall i com s'haurien fet: [estat_final.md](estat_final.md).

### Fotos del tauler

**Inici del sprint:** és la foto de [tancament del Sprint 2](#5-sprint-2), amb les tasques ja repartides.

**Seguiment (primera part):**

| 30 fetes | 37 fetes | 46 fetes | 48 fetes |
| :-: | :-: | :-: | :-: |
| ![Sprint 3 · seguiment (1)](img/sprint3-seguiment-1.png) | ![Sprint 3 · seguiment (2)](img/sprint3-seguiment-2.png) | ![Sprint 3 · seguiment (3)](img/sprint3-seguiment-3.png) | ![Sprint 3 · seguiment (4)](img/sprint3-seguiment-4.png) |

**Seguiment (segona part: seguretat, BBDD i API):**

| Tasques de seguretat repartides | 57 fetes | 60 fetes |
| :-: | :-: | :-: |
| ![Sprint 3 · seguiment (5)](img/sprint3-seguiment-5.png) | ![Sprint 3 · seguiment (6)](img/sprint3-seguiment-6.png) | ![Sprint 3 · seguiment (7)](img/sprint3-seguiment-7.png) |

**Final del projecte:** totes les columnes buides i **63 tasques a *Product Done***.

![Sprint 3 · final](img/sprint3-final.png)

**Retrospectiva:**

- ✅ Ha anat bé:
- ⚠️ A millorar:
- 🔧 Incidències: la VM del router es va aturar; l'enllaç de la DMZ entre router i servidor no funcionava a IsardVDI (resolt); el laboratori no té Internet. Detall a [02_router_i_servidor.md §6](../04-desplegament/02_router_i_servidor.md#6-incidències).

---

## 7. On és la documentació de cada tasca

Moltes tasques del ProofHub diuen "FET QUAN: al repo" i esmenten fitxers com `docs/xarxa.md` o `docs/ssh.md`. Al repositori la documentació està organitzada d'una altra manera. Aquesta taula indica on és cada cosa:

| Fitxer esmentat a la tasca | On és realment | Estat |
| :--- | :--- | :-: |
| `docs/xarxa.md` | [arquitectura.md](../03-arquitectura/arquitectura.md) · [02_router_i_servidor.md §2](../04-desplegament/02_router_i_servidor.md#2-router-r-ncc) | ✅ |
| `docs/dns.md` | [03_serveis.md §6](../04-desplegament/03_serveis.md#6-dns-d-ncc) · [02_router_i_servidor.md §3.2](../04-desplegament/02_router_i_servidor.md#32-resolució-dns-del-servidor) | ✅ |
| `docs/git.md` | [04_git.md](../04-desplegament/04_git.md) | ✅ |
| `docs/bbdd.md` | [03_serveis.md §4](../04-desplegament/03_serveis.md#4-base-de-dades-b-ncc) · [02_router_i_servidor.md §3.3](../04-desplegament/02_router_i_servidor.md#33-docker-compose-i-segmentació-de-xarxes) | ✅ |
| `docs/web.md` | [03_serveis.md §3 i §8](../04-desplegament/03_serveis.md#3-servidor-web-w-ncc) · [02_router_i_servidor.md §3.5](../04-desplegament/02_router_i_servidor.md#35-https-a-la-web) | ⚠️ Falta l'app real |
| `docs/ssh.md` · `docs/ftp.md` | [03_serveis.md §2 i §7](../04-desplegament/03_serveis.md#2-ssh) | ⚠️ Falta el hardening real |
| `docs/api.md` | — | ❌ Pendent |
| `docs/seguretat.md` | [05_seguretat_proposta.md](../04-desplegament/05_seguretat_proposta.md) (port knocking, honeypot, `nmap`, fail2ban) | 📐 Proposta |
| FTPS i domini públic | — | ❌ Pendent |
| Monitor de xarxa | — | ❌ Pendent |
| Script de desplegament | — | ❌ Pendent (a `src/scripts/`) |

<!-- nav-bottom -->
---

⬅️ [Resum dels sprints](sprints.md) · [Estudi previ i justificació tecnològica](../02-analisi/estudi_previ.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
