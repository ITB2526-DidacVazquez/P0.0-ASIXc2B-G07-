# 🧭 Guia de correcció: on trobar cada criteri de la rúbrica

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 📅 [Gestió](README.md)  
> ⬅️ [Estat final del projecte i treball no acabat](estat_final.md) · [Resum dels sprints](sprints.md) ➡️
<!-- /nav-top -->

> Per a cada criteri de la rúbrica del P0.0, on és l'evidència dins del repositori.

## Índex

1. [Anàlisi (RA1)](#1-anàlisi-ra1)
2. [Planificació (RA2, RA3)](#2-planificació-ra2-ra3)
3. [Execució (RA1, RA2, RA3, RA4)](#3-execució-ra1-ra2-ra3-ra4)
4. [Comprovació (RA2, RA3, RA4)](#4-comprovació-ra2-ra3-ra4)
5. [Presentació i documentació (RA2, RA3, RA4)](#5-presentació-i-documentació-ra2-ra3-ra4)

---

## 1. Anàlisi (RA1)

| Criteri | On és |
| :--- | :--- |
| Estudi previ de les tecnologies disponibles i empreses al mercat | [Estudi previ §4 · Elecció tecnològica](../02-analisi/estudi_previ.md#4-elecció-tecnològica) (opcions triades, alternatives i justificació) |
| Recopila informació per al projecte | [Estudi previ §2 · Requisits](../02-analisi/estudi_previ.md#2-requisits-de-lenunciat) · [Evidències finals](../07-proves/evidencies_finals.md) |
| Anàlisi de mercat (solucions existents, necessitats) | [Estudi previ §4](../02-analisi/estudi_previ.md#4-elecció-tecnològica) · [Comparació d'alternatives d'arquitectura](../03-arquitectura/arquitectura.md#70-per-què-aquesta-composició-i-no-una-altra) |

## 2. Planificació (RA2, RA3)

| Criteri | On és |
| :--- | :--- |
| Planifica, dissenya i identifica recursos i logística per fases | [Estudi previ §3 · Planificació](../02-analisi/estudi_previ.md#3-planificació-proofhub-i-sprints) · [Resum dels sprints](sprints.md) · [Arquitectura](../03-arquitectura/arquitectura.md) |
| Criteris de rendiment i disponibilitat | [Evidències: recursos del servidor](../07-proves/evidencies_finals.md#recursos) · [Riscos de disponibilitat (T10, T11)](../06-riscos/pla_riscos.md#2-riscos-tècnics-del-projecte) · [Justificació §7.3](../03-arquitectura/arquitectura.md#73-un-sol-servidor-per-a-tots-els-serveis) |
| Riscos laborals i tècnics, pla de prevenció | [Pla de riscos](../06-riscos/pla_riscos.md) |

## 3. Execució (RA1, RA2, RA3, RA4)

| Criteri | On és |
| :--- | :--- |
| Control de les tasques durant el projecte | [ProofHub: tauler, tasques i fotos de cada sprint](proofhub.md) · [Resum dels sprints](sprints.md) · historial de commits del repositori |
| Aplica les tecnologies i metodologies del curs (seguretat, virtualització, xarxes) | [Arquitectura v3 i justificació](../03-arquitectura/arquitectura.md) · [Router: firewall, NAT, DHCP](../04-desplegament/02_router_i_servidor.md#2-router-r-ncc) · [Servidor: Docker, xarxes, HTTPS](../04-desplegament/02_router_i_servidor.md#3-servidor-dmz-s-ncc) · [Fitxers de configuració](../../src/) |
| Executa el projecte | [Estat final §1 · Requisits amb la seva prova](estat_final.md#1-requisits-de-lenunciat) · [Evidències finals](../07-proves/evidencies_finals.md) |

## 4. Comprovació (RA2, RA3, RA4)

| Criteri | On és |
| :--- | :--- |
| Joc de proves per validar la solució (automatització, contingència, monitorització i seguretat) | [Pla de proves](../07-proves/pla_de_proves.md) · [Evidències finals](../07-proves/evidencies_finals.md) · [Proves de seguretat amb `nmap` (proposta)](../04-desplegament/05_seguretat_proposta.md#4-proves-de-seguretat-amb-nmap) · [Pla de contingència i còpies](../06-riscos/pla_riscos.md#4-pla-de-contingència-i-còpies-de-seguretat) |
| Documentació del projecte i dels sprints en temps i forma | [README](../../README.md) · [Resum dels sprints](sprints.md) · [Evolució de l'arquitectura](../03-arquitectura/evolucio_arquitectura.md) |

## 5. Presentació i documentació (RA2, RA3, RA4)

| Criteri | On és |
| :--- | :--- |
| Defensa del projecte | [Justificació de les decisions](../03-arquitectura/arquitectura.md#7-justificació-de-les-decisions) · [Estat final §5 · Valoració](estat_final.md#5-valoració) |
| Documentació client (manual d'ús, instal·lació, manteniment, resolució de problemes) | [Manual d'usuari](../05-clients/manual_usuari.md) |
| Documentació administrador (arquitectura, configuracions, instal·lació, manteniment) | [Arquitectura](../03-arquitectura/arquitectura.md) · [Desplegament](../04-desplegament/) · [Fitxers de configuració](../../src/) |
| Competències (autonomia, col·laboració, comunicació) | [ProofHub: reunions i repartiment](proofhub.md) · [Retrospectives](sprints.md) |

<!-- nav-bottom -->
---

⬅️ [Estat final del projecte i treball no acabat](estat_final.md) · [Resum dels sprints](sprints.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
