# 🦺 Pla de prevenció de riscos laborals i tècnics

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 🦺 [Riscos](README.md)  
> ⬅️ [Manual d'usuari i configuració de clients](../05-clients/manual_usuari.md) · [Pla de proves](../07-proves/pla_de_proves.md) ➡️
<!-- /nav-top -->

> Riscos associats al treball amb equips informàtics (PRL) i riscos tècnics del projecte, amb les mesures preventives.

## Índex

1. [Riscos laborals (PRL)](#1-riscos-laborals-prl)
2. [Riscos tècnics del projecte](#2-riscos-tècnics-del-projecte)
3. [Matriu de riscos](#3-matriu-de-riscos)
4. [Pla de contingència i còpies de seguretat](#4-pla-de-contingència-i-còpies-de-seguretat)

---

## 1. Riscos laborals (PRL)

Normativa de referència: **Llei 31/1995** de Prevenció de Riscos Laborals i **RD 488/1997** sobre treball amb pantalles de visualització de dades (PVD).

| Risc | Causa | Mesures preventives |
| :--- | :--- | :--- |
| **Fatiga visual** | Moltes hores davant la pantalla | Regla 20-20-20 (cada 20 min, mirar a 6 m durant 20 s); pantalla a 50–70 cm, a l'alçada dels ulls o lleugerament per sota; evitar reflexos |
| **Trastorns musculoesquelètics** | Postura incorrecta, moviments repetitius | Cadira regulable amb suport lumbar; peus recolzats; colzes a 90°; pauses actives cada hora |
| **Risc elèctric** | Manipulació de cables, regletes sobrecarregades | No manipular equips connectats; no encadenar regletes; avisar el professorat davant qualsevol anomalia |
| **Caigudes i cops** | Cables pel terra, motxilles als passadissos | Mantenir l'espai de treball ordenat; recollir cables |
| **Estrès i fatiga mental** | Terminis ajustats, incidències tècniques | Planificació realista al ProofHub; repartir càrrega de treball; demanar ajuda a temps |
| **Ambient de treball** | Soroll, temperatura, il·luminació | Il·luminació adequada (≈500 lux); ventilació; volum moderat |

## 2. Riscos tècnics del projecte

| # | Risc | Impacte | Mesures preventives |
| :-: | :--- | :--- | :--- |
| T1 | Pèrdua de la configuració d'una VM | Alt | Tota la configuració versionada a Git; documentació pas a pas a `docs/04-desplegament/` |
| T2 | Pèrdua de les dades de MySQL en recrear el contenidor | Alt | Dades a `src/bbdd/data/` (volum persistent); còpies amb `mysqldump` |
| T3 | Filtració de credencials al repositori | Alt | Fitxer `.env` fora de Git (`.gitignore`); no guardar *tokens* ni claus privades |
| T4 | Conflicte d'adreces IP | Mitjà | Taula d'adreçament única a `arquitectura.md`; rang DHCP separat de les IPs fixes |
| T5 | Servei DNS no arrenca (port 53 ocupat) | Mitjà | Desactivar el *stub listener* de `systemd-resolved` |
| T6 | Accés no autoritzat als serveis | Alt | Exposar MySQL només on calgui; `PermitRootLogin no`; tallafoc (`ufw`/`iptables`) |
| T7 | Caiguda o manteniment d'IsardVDI | Mitjà | Treball documentat i reproduïble; possibilitat de recrear l'entorn des del repositori |
| T8 | Conflictes Git entre membres de l'equip | Baix | Branques per tasca, *Pull Requests* i `git pull` abans de començar |
| T9 | Retards en la planificació | Mitjà | Seguiment al ProofHub; revisió al final de cada sprint |
| T10 | **Caiguda del router** (punt únic de fallada) | Alt | Configuració documentada pas a pas ([desplegament §2](../04-desplegament/02_router_i_servidor.md#2-router-r-ncc)) per refer-lo ràpid; firewall permanent amb un servei de `systemd` i `netfilter-persistent`. *Ja va passar al Sprint 2.* |
| T16 | **Xarxes virtuals mal connectades a IsardVDI** (les dues targetes de la DMZ no es veien) | Alt | Comprovar amb `ip neigh` / `arping` que router i servidor es veuen abans de fer proves. *Va passar al Sprint 2.* |
| T17 | **Sense Internet al laboratori** | Mitjà | Instal·lar els paquets quan hi hagi connexió; no dependre d'Internet per a la demo |
| T11 | **Caiguda del servidor DMZ** (tots els serveis en una màquina) | Alt | Tot el servidor és un `docker-compose.yml` versionat: es pot refer en minuts; còpies de la BBDD amb `mysqldump` |
| T12 | **Accés a Portainer** (té el `docker.sock`, control total del servidor) | Alt | Només per HTTPS (9443), port no obert al firewall del router; contrasenya forta; usuari `bchecker` |
| T13 | **Filtració del token de Cloudflare** | Alt | Token al `.env`, mai al repositori; si es filtra, revocar-lo al tauler de Cloudflare |
| T14 | **Accés pels ports publicats a la targeta de gestió** del servidor DMZ, sense passar pel firewall | Mitjà | Publicar els ports només a `172.29.88.10` ([arquitectura §7.11](../03-arquitectura/arquitectura.md#711-la-targeta-de-gestió-del-servidor-dmz)) |
| T15 | **Pèrdua de la configuració HTTPS** en recrear el contenidor web | Mitjà | Certificat i `default-ssl.conf` en volums del `docker-compose.yml` ✅ aplicat |

## 3. Matriu de riscos

Nivell de risc = **Probabilitat × Impacte** (1 = baix, 3 = alt).

| Risc | Probabilitat | Impacte | Nivell | Prioritat |
| :--- | :-: | :-: | :-: | :-: |
| T3 – Filtració de credencials | 2 | 3 | 6 | 🔴 Alta |
| T2 – Pèrdua de dades MySQL | 2 | 3 | 6 | 🔴 Alta |
| T6 – Accés no autoritzat | 2 | 3 | 6 | 🔴 Alta |
| T1 – Pèrdua de configuració | 1 | 3 | 3 | 🟡 Mitjana |
| T4 – Conflicte d'IPs | 2 | 2 | 4 | 🟡 Mitjana |
| T5 – Port 53 ocupat | 2 | 2 | 4 | 🟡 Mitjana |
| T7 – Caiguda d'IsardVDI | 1 | 2 | 2 | 🟢 Baixa |
| T9 – Retards | 2 | 2 | 4 | 🟡 Mitjana |
| T10 – Caiguda del router | 3 | 3 | 9 | 🔴 Alta |
| T11 – Caiguda del servidor DMZ | 2 | 3 | 6 | 🔴 Alta |
| T12 – Accés a Portainer | 1 | 3 | 3 | 🟡 Mitjana |
| T13 – Filtració del token de Cloudflare | 1 | 3 | 3 | 🟡 Mitjana |
| T14 – Accés per la targeta de gestió | 2 | 2 | 4 | 🟡 Mitjana |
| T15 – Pèrdua de la configuració HTTPS | 1 | 2 | 2 | 🟢 Baixa (ja en volums) |
| T16 – Xarxes virtuals mal connectades | 3 | 3 | 9 | 🔴 Alta |
| T17 – Sense Internet al laboratori | 3 | 2 | 6 | 🔴 Alta |
| T8 – Conflictes Git | 2 | 1 | 2 | 🟢 Baixa |

## 4. Pla de contingència i còpies de seguretat

### Còpia de la base de dades

```bash
sudo docker exec B-NCC mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" barcelona_edu \
  > backup_equipaments_$(date +%F).sql
```

### Restauració

```bash
sudo docker exec -i B-NCC mysql -uroot -p barcelona_edu < backup_equipaments_AAAA-MM-DD.sql
```

### Recuperació completa del servidor

1. Crear una VM nova segons [01_mvp_sprint1.md](../04-desplegament/01_mvp_sprint1.md).
2. Clonar el repositori ([04_git.md](../04-desplegament/04_git.md#6-pujada-a-producció)).
3. Recrear el fitxer `src/.env`.
4. `sudo docker compose up -d`.
5. Restaurar la darrera còpia de la BBDD.
6. Executar el [pla de proves](../07-proves/pla_de_proves.md).

<!-- nav-bottom -->
---

⬅️ [Manual d'usuari i configuració de clients](../05-clients/manual_usuari.md) · [Pla de proves](../07-proves/pla_de_proves.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
