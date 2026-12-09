# 🚀 Projecte P0.0: Desplegament d’Infraestructura i Serveis

> **Mòdul:** MP14 - Projecte Intermodular d'Administració de Sistemes Informàtics en Xarxa (ASIX)
> **Grup:** `P0.0-ASIXc2B-G07`
> **Curs:** 2025-2026

---

## 📑 Índex de continguts

**En aquesta pàgina**

1. [👥 Integrants de l'equip](#-integrants-de-lequip)
2. [📌 Descripció del projecte](#-descripció-del-projecte)
3. [🗺️ Mapa de xarxa (arquitectura v3)](#️-mapa-de-xarxa-arquitectura-v3)
4. [🔄 Evolució de l'arquitectura](#-evolució-de-larquitectura)
5. [🌳 Estructura del repositori](#-estructura-del-repositori)
6. [🔑 Accés per a la correcció](#-accés-per-a-la-correcció)

**Documentació**

| Àrea | Document | Contingut |
| :--- | :--- | :--- |
| 🏁 **Estat final** | [**Estat final i treball no acabat**](docs/00-gestio/estat_final.md) | Requisits complerts amb la seva prova, què falta i com s'hauria fet |
| 📅 Gestió | [Gestió amb ProofHub](docs/00-gestio/proofhub.md) | Dinàmica de treball, tasques i fotos del tauler de cada sprint |
| 📅 Gestió | [Guia del Sprint 1](docs/00-gestio/guia_sprint1.md) | Llista de comprovació per tancar el Sprint 1 |
| 🔍 Anàlisi | [Estudi previ](docs/01-analisi/estudi_previ.md) | Requisits, planificació i elecció tecnològica |
| 🗺️ Arquitectura | [Arquitectura actual (v3)](docs/02-admin/arquitectura.md) | Mapa, IPs, firewall i **justificació de les decisions** |
| 🗺️ Arquitectura | [Evolució de l'arquitectura](docs/02-admin/evolucio_arquitectura.md) | v1 → v2 → v3: què vam fer, per què ho vam canviar i què conservem |
| 🗺️ Arquitectura | [Arquitectura v2 (històric)](docs/02-admin/historic/arquitectura_v2_sprint1.md) | Disseny del Sprint 1 amb tres servidors |
| ⚙️ Desplegament | [Desplegament Sprints 2-3](docs/02-admin/desplegament_sprint2.md) | Router (DHCP, firewall, NAT) i servidor DMZ (Docker, HTTPS, Portainer, Cloudflare) |
| ⚙️ Desplegament | [Guia del MVP (Sprint 1)](docs/02-admin/MVP_sprint1_infraestructura-config.md) | VMs a IsardVDI, Netplan, instal·lació de Docker i proves |
| 🛡️ Seguretat | [Millores de seguretat (proposta)](docs/02-admin/seguretat_proposta.md) | Port knocking, honeypot i proves amb `nmap`: disseny no implementat per falta de temps |
| ⚙️ Desplegament | [Serveis](docs/02-admin/serveis.md) | Configuració de cada servei (fitxers del Sprint 1, a `src/sprint1/`) |
| ⚙️ Desplegament | [Flux de treball Git](docs/02-admin/git_workflow.md) | Clau SSH, ordres Git i pujada a producció |
| 💻 Clients | [Manual d'usuari](docs/03-client/manual_usuari.md) | Configuració dels clients i accés als serveis |
| 🦺 Riscos | [Pla de riscos](docs/04-prl/pla_riscos.md) | PRL, riscos tècnics i còpies de seguretat |
| ✅ Proves | [**Evidències finals**](docs/05-proves/evidencies_finals.md) | 48 captures reals del router, del servidor i de la web (09/12) |
| ✅ Proves | [Pla de proves](docs/05-proves/test_plan.md) | Banc de proves i registre d'execució |

---

## 👥 Integrants de l'Equip

| Nom i Cognoms | Usuari GitHub | Rol Principal |
| :--- | :--- | :--- |
| **Dídac Vázquez** | [DidacVazquez](https://github.com/ITB2526-DidacVazquez) | Coordinador Git / Administrador de Xarxa |
| **Nom Integrant 2** | [LiamTebar](https://github.com/) | Administrador de Serveis (DMZ / Intranet) |
| **Nom Integrant 3** | [GerardRomo](https://github.com/) | Desenvolupador i Documentació / PRL |

---

## 📌 Descripció del Projecte

Aquest projecte té com a objectiu el disseny, configuració i desplegament d'una **infraestructura de xarxa multicapa** per suportar una aplicació web i serveis de xarxa (Web, FTP, SSH, BBDD, DHCP, DNS i monitor).

L'arquitectura actual (**v3**) té dues màquines de servei:

- **`R-NCC` · Router:** connecta les xarxes NAT, DMZ i Intranet, i fa d'enrutador, **NAT**, **DHCP** i **firewall**.
- **`S-NCC` · Servidor DMZ:** tots els serveis en contenidors **Docker** (web, BBDD, FTP, DNS, Portainer i Cloudflare Tunnel). La BBDD és en una xarxa interna a la qual només pot accedir la web.

---

## 🗺️ Mapa de xarxa (arquitectura v3)

![Mapa de xarxa v3](docs/img/arquitectura_xarxa_v3.png)

| Equip | Xarxa | Adreça IP | Gateway | DNS | Serveis |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`R-NCC`** (router) | NAT / DMZ / Intranet | DHCP · `172.29.88.233` · `172.29.99.233` | — | — | Enrutament, NAT, DHCP, firewall |
| **`S-NCC`** (servidor DMZ) | DMZ | `172.29.88.10/24` | `172.29.88.233` | `172.29.88.10` | Web, BBDD, FTP, DNS, Portainer, Cloudflare Tunnel |
| **Clients** (Windows i Linux) | Intranet | DHCP `172.29.99.100-200` | `172.29.99.233` | `172.29.88.10` | — |

Detall i justificació: [arquitectura.md](docs/02-admin/arquitectura.md).

---

## 🔄 Evolució de l'arquitectura

La infraestructura ha anat canviant segons el que hem après i les necessitats del projecte. Conservem totes les versions:

| Versió | Sprint | Què és | Document |
| :-: | :--- | :--- | :--- |
| **v1** | 1 | MVP: una sola VM fa de router i de servidor | [Guia del MVP](docs/02-admin/MVP_sprint1_infraestructura-config.md) |
| **v2** | 1 | Disseny amb router i tres servidors, i la BBDD en una xarxa aïllada | [Arquitectura v2](docs/02-admin/historic/arquitectura_v2_sprint1.md) · [diagrama](docs/img/arquitectura_xarxa_v2.png) |
| **v3** | 2-3 | Router separat + un servidor DMZ amb Docker | [Arquitectura actual](docs/02-admin/arquitectura.md) |

Per què vam passar de la v2 a la v3: [evolucio_arquitectura.md](docs/02-admin/evolucio_arquitectura.md).

---

## 🌳 Estructura del repositori

```text
P0.0-ASIXc2B-G07/
├── README.md                      # Presentació i índex principal del projecte
├── docs/
│   ├── 00-gestio/                 # Gestió del projecte: ProofHub, sprints i retrospectives
│   │   ├── estat_final.md        # Estat final i treball no acabat
│   │   ├── proofhub.md
│   │   ├── guia_sprint1.md        # Llista de comprovació per tancar el Sprint 1
│   │   └── img/                   # Fotos del tauler de cada sprint i de les reunions
│   ├── img/                       # Mapes de xarxa: v3 (actual, PNG + SVG) i v2 (Packet Tracer)
│   ├── 01-analisi/                # Estudi previ i justificació tecnològica (RA1)
│   │   └── estudi_previ.md
│   ├── 02-admin/                  # Manuals de configuració d'administrador (RA3, RA4)
│   │   ├── arquitectura.md        # Arquitectura actual (v3) i justificació de decisions
│   │   ├── evolucio_arquitectura.md  # Registre de decisions: v1 → v2 → v3
│   │   ├── desplegament_sprint2.md   # Configuració del router i del servidor DMZ (Sprints 2-3)
│   │   ├── seguretat_proposta.md     # Port knocking, honeypot i nmap (proposta no implementada)
│   │   ├── MVP_sprint1_infraestructura-config.md  # Guia de desplegament del MVP (v1)
│   │   ├── serveis.md             # Guia de serveis (SSH, Web, BBDD, DHCP, DNS, FTP...)
│   │   ├── git_workflow.md        # Procediment i comandes del flux de treball Git
│   │   └── historic/
│   │       └── arquitectura_v2_sprint1.md  # Disseny del Sprint 1 (v2), sense canvis
│   ├── 03-client/                 # Manuals d'usuari i configuració de clients (RA3, RA4)
│   │   └── manual_usuari.md
│   ├── 04-prl/                    # Pla de Prevenció de Riscos Laborals i Tècnics (RA3)
│   │   └── pla_riscos.md
│   └── 05-proves/                 # Pla de qualitat i banc de proves (RA2)
│       ├── evidencies_finals.md  # 48 captures reals (09/12)
│       ├── test_plan.md
│       └── img/                   # Captures de les proves (mvp-* i s2-*)
└── src/                           # Fitxers de configuració reals desplegats (v3)
    ├── docker-compose.yml         # Serveis del servidor DMZ S-NCC (xarxes frontend_net i backend_net)
    ├── .env.example               # Plantilla de variables (contrasenyes i token de Cloudflare)
    ├── .gitignore                 # .env, clau privada i dades
    ├── dns/config/
    │   ├── named.conf             # Configuració de BIND9
    │   └── db.bchecker.cat        # Zona bchecker.cat (www, r, r-ncc)
    ├── router/                    # Router R-NCC
    │   ├── iptables-rules.sh      # Firewall
    │   ├── iptables-rules.service # Càrrega del firewall en arrencar
    │   ├── dhcpd.conf             # Servidor DHCP
    │   └── 50-cloud-init.yaml     # Netplan
    ├── servidor/
    │   └── 50-cloud-init.yaml     # Netplan del servidor DMZ
    └── sprint1/                   # Fitxers del Sprint 1 (perfils, app de consulta, inicialització de MySQL)
```

> ⏳ El codi del panell web (`app/`) i l'script `bbdd/init.sql` funcionen al servidor però no s'han pujat al repositori. Vegeu [estat_final.md §3.5](docs/00-gestio/estat_final.md#35-codi-de-laplicació-web-i-de-la-bbdd).

---

## 🔑 Accés per a la correcció

Tots els sistemes i serveis tenen l'usuari **`bchecker`** amb contrasenya **`bchecker121`**.
