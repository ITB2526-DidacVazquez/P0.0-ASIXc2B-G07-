# 🏃 Resum dels sprints

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 📅 [Gestió](README.md)  
> ⬅️ [Guia de correcció: on trobar cada criteri de la rúbrica](guia_rubrica.md) · [Gestió del projecte (ProofHub)](proofhub.md) ➡️
<!-- /nav-top -->

> Una fitxa per sprint amb tot el que s'hi va fer: objectiu, tasques, fotos del tauler, documentació, evidències i retrospectiva.
> El detall complet de cada tasca és al [ProofHub](proofhub.md).

## Índex

1. [Visió general](#1-visió-general)
2. [Sprint 1 · Base del projecte i MVP](#2-sprint-1--base-del-projecte-i-mvp)
3. [Sprint 2 · Router, firewall i servidor DMZ](#3-sprint-2--router-firewall-i-servidor-dmz)
4. [Sprint 3 · Serveis, aplicació, seguretat i tancament](#4-sprint-3--serveis-aplicació-seguretat-i-tancament)
5. [Evolució entre sprints](#5-evolució-entre-sprints)

---

## 1. Visió general

```mermaid
timeline
    title Projecte P0.0 · G07
    Sprint 1 : Repositori i documentació
             : Pla d'IPs i diagrama (v2)
             : MVP en una sola VM (v1)
    Sprint 2 : Arquitectura v3
             : Router R-NCC (DHCP, NAT, firewall)
             : Servidor DMZ amb Docker
             : CSV carregat a MySQL
    Sprint 3 : Clients per DHCP
             : HTTPS, Portainer, Cloudflare
             : Correccions finals i evidències
             : 63 tasques a Product Done
```

| Sprint | Dates (planificades) | Objectiu | Tasques fetes | Arquitectura |
| :-: | :--- | :--- | :-: | :-: |
| [**1**](#2-sprint-1--base-del-projecte-i-mvp) | 07/10 – 20/10 | Base del projecte i MVP | 5 de 6 | [v1](../04-desplegament/01_mvp_sprint1.md) · [v2](../03-arquitectura/historic/arquitectura_v2_sprint1.md) |
| [**2**](#3-sprint-2--router-firewall-i-servidor-dmz) | 21/10 – 03/11 | Router i servidor DMZ | 24 al tauler | [v3](../03-arquitectura/arquitectura.md) |
| [**3**](#4-sprint-3--serveis-aplicació-seguretat-i-tancament) | 04/11 – 18/11 (allargat fins al 09/12) | Serveis, seguretat i tancament | 63 al tauler | [v3](../03-arquitectura/arquitectura.md) |

> ℹ️ El Sprint 3 es va allargar més enllà de la data prevista per les incidències de l'entorn (VM del router aturada, enllaç de la DMZ mal connectat i laboratori sense Internet).

---

## 2. Sprint 1 · Base del projecte i MVP

| | |
| :--- | :--- |
| **Objectiu** | Preparar la base: repositori, pla d'adreçament, diagrama, xarxes virtuals i un primer prototip que funcioni |
| **Dates** | 07/10 – 20/10 |
| **Resultat** | MVP amb tots els serveis (web, DNS, MySQL, FTP) en una sola VM, accessible des dels clients Windows i Linux |

**Tasques principals**

- ✅ Repositori GitHub i arbre de documentació Markdown
- ✅ Descàrrega i anàlisi del CSV d'equipaments d'educació
- ✅ Pla d'adreçament IP (DMZ, Intranet, NAT)
- ✅ Diagrama d'arquitectura (Packet Tracer)
- ✅ Xarxes virtuals a IsardVDI
- ⏳ Plantilla de VM Linux amb l'usuari `bchecker` (passa al Sprint 2)

**Tauler**

| Inici | Final |
| :-: | :-: |
| ![Sprint 1 · inici](img/sprint1-inici.png) | ![Sprint 1 · final](img/sprint1-final.png) |

**Documentació generada**

| Document | Contingut |
| :--- | :--- |
| [Estudi previ](../02-analisi/estudi_previ.md) | Requisits, planificació i elecció tecnològica |
| [Guia del MVP](../04-desplegament/01_mvp_sprint1.md) | VMs, Netplan, Docker i proves del MVP |
| [Arquitectura v2](../03-arquitectura/historic/arquitectura_v2_sprint1.md) | Disseny amb tres servidors i la BBDD aïllada |
| [Guia de tancament del Sprint 1](historic/guia_sprint1.md) | Llista de comprovació del sprint |

**Evidències:** [proves del MVP amb captures](../04-desplegament/01_mvp_sprint1.md#5-proves-realitzades) · [reunió de seguiment](proofhub.md#reunions)

**Retrospectiva** *(📝 esborrany per revisar per l'equip)*

| ✅ Ha anat bé | ⚠️ A millorar | 🔧 Incidències |
| :--- | :--- | :--- |
| Tenir un MVP funcionant ràpid ens va permetre trobar els problemes reals aviat | Posar responsable i data a totes les tasques del ProofHub | Conflicte d'IPs entre router i client |
| Documentar des del primer dia a GitHub | Fer la foto d'inici del tauler el primer dia del sprint | Ruta per defecte duplicada per la xarxa `Default` d'IsardVDI |
| | | Error SSH/LDAP en fer `git push` |

---

## 3. Sprint 2 · Router, firewall i servidor DMZ

| | |
| :--- | :--- |
| **Objectiu** | Arquitectura definitiva: router separat amb DHCP, NAT i firewall; servidor DMZ amb tots els serveis en Docker; BBDD amb el CSV carregat |
| **Dates** | 21/10 – 03/11 |
| **Decisió clau** | Passar del disseny de tres servidors (v2) a **router + un servidor DMZ** (v3). [Per què →](../03-arquitectura/evolucio_arquitectura.md#4-v3--router--servidor-dmz-amb-docker-sprints-2-i-3) |
| **Resultat** | Router amb DHCP i firewall; servidor DMZ amb web, BBDD aïllada, FTP, DNS, Portainer i Cloudflare |

**Tasques principals**

- ✅ VM del router `R-NCC` amb 3 interfícies, *IP forwarding* i NAT
- ✅ Servidor DHCP a la Intranet
- ✅ Firewall entre zones (`iptables`)
- ✅ Servidor DNS amb la zona i els registres `R` i `R-NCC`
- ✅ Taula de la BBDD i càrrega del CSV (2.711 files)
- ✅ Documentació de la xarxa, el DNS i el flux de Git

**Tauler**

| Inici | Final |
| :-: | :-: |
| ![Sprint 2 · inici](img/sprint2-inici-1.png) | ![Sprint 2 · final](img/sprint2-final.png) |

**Documentació generada**

| Document | Contingut |
| :--- | :--- |
| [Arquitectura v3](../03-arquitectura/arquitectura.md) | Mapa, IPs, firewall i justificació |
| [Evolució de l'arquitectura](../03-arquitectura/evolucio_arquitectura.md) | Per què vam canviar de la v2 a la v3 |
| [Router i servidor](../04-desplegament/02_router_i_servidor.md) | DHCP, firewall, NAT i Docker |
| [Flux de treball Git](../04-desplegament/04_git.md) | Clau SSH i pujada a producció |

**Evidències:** [captures de configuració del router i del servidor](../04-desplegament/02_router_i_servidor.md#2-router-r-ncc) · [DHCP al client Windows](../04-desplegament/02_router_i_servidor.md#4-clients)

**Retrospectiva** *(📝 esborrany per revisar per l'equip)*

| ✅ Ha anat bé | ⚠️ A millorar | 🔧 Incidències |
| :--- | :--- | :--- |
| Separar el router dels serveis va fer la DMZ real | Comprovar les xarxes d'IsardVDI abans de configurar res | La VM del router es va aturar |
| Aïllar la BBDD amb una xarxa interna de Docker, sense gastar una VM | Provar cada canvi de Docker abans de donar-lo per bo | En separar les xarxes Docker, alguns serveis van deixar de respondre |
| Justificar els canvis d'arquitectura per escrit | | L'HTTPS no estava configurat |

---

## 4. Sprint 3 · Serveis, aplicació, seguretat i tancament

| | |
| :--- | :--- |
| **Objectiu** | Clients per DHCP, aplicació web, SSH, FTP, firewall ajustat, millores de seguretat i documentació final |
| **Dates** | 04/11 – 18/11, allargat fins al 09/12 |
| **Resultat** | Router i servidor configurats i verificats amb 48 captures; 63 tasques a *Product Done* |

**Tasques principals**

- ✅ Clients Windows i Linux per DHCP
- ✅ Firewall definitiu, permanent i sense duplicats
- ✅ HTTPS persistent i Portainer per HTTPS
- ✅ Hostnames `R-NCC` i `S-NCC`, `root` de MySQL només local
- ✅ Enllaç de la DMZ i usuari `bchecker` a Portainer
- ⚠️ Aplicació que mostri les taules, monitor de xarxa, FTPS, API i BBDD segmentada: [no acabats](estat_final.md#3-treball-no-acabat)
- 📐 Port knocking, honeypot i `nmap`: [documentats com a proposta](../04-desplegament/05_seguretat_proposta.md)

**Tauler**

| Seguiment | Final |
| :-: | :-: |
| ![Sprint 3 · seguiment](img/sprint3-seguiment-4.png) | ![Sprint 3 · final](img/sprint3-final.png) |

**Documentació generada**

| Document | Contingut |
| :--- | :--- |
| [Router i servidor §2.4 i §3](../04-desplegament/02_router_i_servidor.md#24-firewall-definitiu-2511) | Firewall definitiu, HTTPS, Portainer i Cloudflare |
| [Seguretat (proposta)](../04-desplegament/05_seguretat_proposta.md) | Port knocking, honeypot i `nmap` |
| [Evidències finals](../07-proves/evidencies_finals.md) | 48 captures reals |
| [Estat final](estat_final.md) | Requisits, treball no acabat i valoració |

**Retrospectiva** *(📝 esborrany per revisar per l'equip)*

| ✅ Ha anat bé | ⚠️ A millorar | 🔧 Incidències |
| :--- | :--- | :--- |
| Firewall comentat, permanent i verificat des de fora | No tancar tasques al ProofHub sense la seva captura | L'enllaç de la DMZ estava mal connectat a IsardVDI |
| Totes les evidències reunides en un sol document | Pujar el codi al repositori a mesura que es fa | El laboratori no té Internet (Cloudflare i fail2ban) |
| Documentar honestament el que no ha donat temps de fer | Calcular millor el temps de les tasques de seguretat | Regles del firewall duplicades amb `netfilter-persistent` |

---

## 5. Evolució entre sprints

| | Sprint 1 | Sprint 2 | Sprint 3 |
| :--- | :-: | :-: | :-: |
| Màquines de servei | 1 (MVP) | 2 | 2 |
| Firewall | ❌ | ✅ bàsic | ✅ definitiu i permanent |
| DHCP | ❌ | ✅ | ✅ |
| BBDD amb el CSV | ❌ | ✅ | ✅ |
| BBDD aïllada | ❌ | ✅ | ✅ |
| HTTPS | ❌ | ❌ | ✅ |
| Tasques fetes al ProofHub | 5 | 24 | 63 |

<!-- nav-bottom -->
---

⬅️ [Guia de correcció: on trobar cada criteri de la rúbrica](guia_rubrica.md) · [Gestió del projecte (ProofHub)](proofhub.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
