# 🚀 Projecte P0.0: Desplegament d’Infraestructura i Serveis

> **Mòdul:** MP14 - Projecte Intermodular d'Administració de Sistemes Informàtics en Xarxa (ASIX)
> **Grup:** `P0.0-ASIXc2B-G07`
> **Curs:** 2025-2026

---

## 📑 Índex de continguts

1. [👥 Integrants de l'equip](#-integrants-de-lequip)
2. [📌 Descripció del projecte](#-descripció-del-projecte)
3. [🗺️ Mapa de xarxa](#️-mapa-de-xarxa)
4. [📚 Documentació](#-documentació)
5. [🌳 Estructura del repositori](#-estructura-del-repositori)
6. [🔑 Accés per a la correcció](#-accés-per-a-la-correcció)

---

## 👥 Integrants de l'equip

| Nom i Cognoms | Usuari GitHub | Rol Principal |
| :--- | :--- | :--- |
| **Dídac Vázquez** | [DidacVazquez](https://github.com/ITB2526-DidacVazquez) | Coordinador Git / Administrador de Xarxa |
| **Nom Integrant 2** | [LiamTebar](https://github.com/) | Administrador de Serveis (DMZ / Intranet) |
| **Nom Integrant 3** | [GerardRomo](https://github.com/) | Desenvolupador i Documentació / PRL |

---

## 📌 Descripció del projecte

Disseny, configuració i desplegament d'una **infraestructura de xarxa multicapa** per a una aplicació web i serveis de xarxa: Web, FTP, SSH, BBDD, DHCP, DNS i monitor.

L'arquitectura final (**v3**) té dues màquines de servei:

- **`R-NCC` · Router:** connecta les xarxes NAT, DMZ i Intranet, i fa d'enrutador, **NAT**, **DHCP** i **firewall**.
- **`S-NCC` · Servidor DMZ:** tots els serveis en contenidors **Docker** (web, BBDD, FTP, DNS, Portainer i Cloudflare Tunnel). La BBDD és en una xarxa interna a la qual només pot accedir la web.

L'arquitectura ha evolucionat al llarg dels sprints (v1 → v2 → v3); el perquè de cada canvi és a [evolucio_arquitectura.md](docs/03-arquitectura/evolucio_arquitectura.md).

> 🏁 **Estat del projecte:** què està fet (amb la seva prova) i què no ha donat temps d'acabar → [estat_final.md](docs/01-gestio/estat_final.md).
>
> 🏃 **Sprint a sprint:** [resum dels tres sprints](docs/01-gestio/sprints.md).

---

## 🗺️ Mapa de xarxa

![Mapa de xarxa v3](docs/03-arquitectura/img/arquitectura_xarxa_v3.png)

| Equip | Xarxa | Adreça IP | Gateway | DNS | Serveis |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`R-NCC`** (router) | NAT / DMZ / Intranet | DHCP · `172.29.88.233` · `172.29.99.233` | — | — | Enrutament, NAT, DHCP, firewall |
| **`S-NCC`** (servidor DMZ) | DMZ | `172.29.88.10/24` | `172.29.88.233` | `172.29.88.10` | Web, BBDD, FTP, DNS, Portainer, Cloudflare Tunnel |
| **Clients** (Windows i Linux) | Intranet | DHCP `172.29.99.100-200` | `172.29.99.233` | `172.29.88.10` | — |

Domini intern: **`bchecker.cat`** (`www`, `r` i `r-ncc`). Detall i justificació: [arquitectura.md](docs/03-arquitectura/arquitectura.md).

---

## 📚 Documentació

Els documents estan numerats en l'ordre lògic del projecte: primer la gestió i l'anàlisi, després el disseny i el desplegament, i al final les proves. Cada document té enllaços al **document anterior i al següent**, i cada carpeta té el seu propi índex. Ordre de lectura complet: [📚 docs/](docs/README.md).

> 🧭 **Per corregir:** la [guia de correcció](docs/01-gestio/guia_rubrica.md) indica on és cada criteri de la rúbrica.

| # | Carpeta | Document | Contingut |
| :-: | :--- | :--- | :--- |
| 1 | [**Gestió**](docs/01-gestio/README.md) | [🏁 Estat final](docs/01-gestio/estat_final.md) | Requisits de l'enunciat amb la seva prova, treball no acabat i valoració |
| | | [🧭 Guia de correcció](docs/01-gestio/guia_rubrica.md) | On trobar cada criteri de la rúbrica |
| | | [🏃 Resum dels sprints](docs/01-gestio/sprints.md) | Una fitxa per sprint: objectiu, tasques, tauler, documentació i retrospectiva |
| | | [📅 ProofHub](docs/01-gestio/proofhub.md) | Dinàmica de treball, tasques i fotos del tauler de cada sprint |
| 2 | [**Anàlisi**](docs/02-analisi/README.md) | [🔍 Estudi previ](docs/02-analisi/estudi_previ.md) | Requisits, planificació i elecció tecnològica |
| 3 | [**Arquitectura**](docs/03-arquitectura/README.md) | [🗺️ Arquitectura (v3)](docs/03-arquitectura/arquitectura.md) | Mapa, IPs, firewall i **justificació de les decisions** |
| | | [🔄 Evolució](docs/03-arquitectura/evolucio_arquitectura.md) | v1 → v2 → v3: què vam fer, per què ho vam canviar i què conservem |
| 4 | [**Desplegament**](docs/04-desplegament/README.md) | [1. MVP (Sprint 1)](docs/04-desplegament/01_mvp_sprint1.md) | VMs a IsardVDI, Netplan, instal·lació de Docker i primeres proves |
| | | [2. Router i servidor (Sprints 2-3)](docs/04-desplegament/02_router_i_servidor.md) | DHCP, firewall i NAT al router; Docker, DNS, HTTPS, Portainer i Cloudflare al servidor |
| | | [3. Serveis](docs/04-desplegament/03_serveis.md) | Configuració de referència de cada servei |
| | | [4. Git](docs/04-desplegament/04_git.md) | Clau SSH, ordres Git i pujada a producció |
| | | [5. Seguretat (proposta)](docs/04-desplegament/05_seguretat_proposta.md) | Port knocking, honeypot i proves amb `nmap` (no implementat) |
| 5 | [**Clients**](docs/05-clients/README.md) | [💻 Manual d'usuari](docs/05-clients/manual_usuari.md) | Configuració dels clients i accés als serveis |
| 6 | [**Riscos**](docs/06-riscos/README.md) | [🦺 Pla de riscos](docs/06-riscos/pla_riscos.md) | PRL, riscos tècnics i còpies de seguretat |
| 7 | [**Proves**](docs/07-proves/README.md) | [✅ Evidències finals](docs/07-proves/evidencies_finals.md) | 48 captures reals del router, del servidor i de la web |
| | | [📋 Pla de proves](docs/07-proves/pla_de_proves.md) | Banc de proves i registre d'execució |

---

## 🌳 Estructura del repositori

```text
P0.0-ASIXc2B-G07/
├── README.md                          # Aquesta pàgina
├── docs/
│   ├── README.md                      # Índex de la documentació i ordre de lectura
│   ├── 01-gestio/
│   │   ├── estat_final.md             # Estat final i treball no acabat
│   │   ├── guia_rubrica.md            # On trobar cada criteri de la rúbrica
│   │   ├── sprints.md                 # Resum de cada sprint
│   │   ├── proofhub.md                # Sprints, tasques i fotos del tauler
│   │   ├── img/                       # Fotos del ProofHub i de les reunions
│   │   └── historic/guia_sprint1.md   # Llista de comprovació del Sprint 1
│   ├── 02-analisi/
│   │   └── estudi_previ.md
│   ├── 03-arquitectura/
│   │   ├── arquitectura.md            # Arquitectura v3 i justificació
│   │   ├── evolucio_arquitectura.md   # Registre de decisions v1 → v2 → v3
│   │   ├── img/                       # Diagrames de xarxa (v2 i v3)
│   │   └── historic/                  # Disseny v2 del Sprint 1
│   ├── 04-desplegament/
│   │   ├── 01_mvp_sprint1.md
│   │   ├── 02_router_i_servidor.md
│   │   ├── 03_serveis.md
│   │   ├── 04_git.md
│   │   └── 05_seguretat_proposta.md
│   ├── 05-clients/
│   │   └── manual_usuari.md
│   ├── 06-riscos/
│   │   └── pla_riscos.md
│   └── 07-proves/
│       ├── evidencies_finals.md
│       ├── pla_de_proves.md
│       └── img/                       # Captures: sprint1/, sprint2/ i final/
└── src/                               # Fitxers de configuració
    ├── router/                        # Router R-NCC
    │   ├── iptables-rules.sh          # Firewall
    │   ├── iptables-rules.service     # Càrrega del firewall en arrencar
    │   ├── dhcpd.conf                 # Servidor DHCP
    │   └── netplan/50-cloud-init.yaml
    ├── servidor/                      # Servidor DMZ S-NCC (= /home/isard/proyecto-p00)
    │   ├── docker-compose.yml         # Els 6 contenidors i les xarxes frontend_net / backend_net
    │   ├── .env.example               # Plantilla de contrasenyes i token (el .env no es puja)
    │   ├── dns/config/                # named.conf i zona bchecker.cat
    │   └── netplan/50-cloud-init.yaml
    └── sprint1/                       # Fitxers del Sprint 1 (perfils, app de consulta, inicialització de MySQL)
```

---

## 🔑 Accés per a la correcció

Tots els sistemes i serveis tenen l'usuari **`bchecker`** amb contrasenya **`bchecker121`**.
