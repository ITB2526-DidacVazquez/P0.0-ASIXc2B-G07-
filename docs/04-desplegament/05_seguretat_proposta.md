# 🛡️ Millores de seguretat: proposta (no implementada)

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · ⚙️ [Desplegament](README.md)  
> ⬅️ [Control de versions i pujades a producció](04_git.md) · [Manual d'usuari i configuració de clients](../05-clients/manual_usuari.md) ➡️
<!-- /nav-top -->

> 📐 **Aquest document és una proposta.** Per falta de temps, **no s'ha implementat** a la infraestructura. Explica com ho faríem, per què i com ho comprovaríem, adaptat a la nostra arquitectura v3 ([arquitectura.md](../03-arquitectura/arquitectura.md)).
>
> Si en algun moment s'implementa, cal afegir les captures i canviar l'estat d'aquesta pàgina.

## Índex

1. [Resum](#1-resum)
2. [Port knocking per a SSH al router](#2-port-knocking-per-a-ssh-al-router)
3. [Honeypot SSH a la DMZ (Cowrie)](#3-honeypot-ssh-a-la-dmz-cowrie)
4. [Proves de seguretat amb nmap](#4-proves-de-seguretat-amb-nmap)
5. [Fail2ban (intentat)](#5-fail2ban-intentat)
6. [Ordre recomanat per implementar-ho](#6-ordre-recomanat-per-implementar-ho)

---

## 1. Resum

| Millora | Què aporta | On aniria | Estat |
| :--- | :--- | :--- | :-: |
| **Port knocking** (`knockd`) | El port SSH del router apareix **tancat** fins que algú "truca" a una seqüència secreta de ports | `R-NCC` | 📐 Proposta |
| **Honeypot** (Cowrie) | Un SSH **fals** a la DMZ que enregistra què intenten fer els atacants | `S-NCC` | 📐 Proposta |
| **Proves amb `nmap`** | Comprovar des de fora que el firewall només deixa veure el que volem | Clients i servidor | 📐 Proposta |
| **Fail2ban** | Bloquejar les IPs que fallen massa vegades la contrasenya SSH | `R-NCC` / `S-NCC` | ⚠️ Intentat, sense èxit (sense Internet) |

Totes tres segueixen la mateixa idea que la resta del projecte: **defensa en profunditat**. Ja tenim un firewall amb política DROP. Aquestes millores hi afegeixen capes: amagar els serveis d'administració, detectar atacs i verificar que les regles funcionen.

---

## 2. Port knocking per a SSH al router

### 2.1 Idea

Ara el router accepta SSH (port 22) des de la Intranet. Qualsevol equip de la Intranet pot veure que el port està obert i intentar endevinar contrasenyes.

Amb **port knocking**, el port 22 està **tancat per a tothom**. Només s'obre, durant uns segons i **només per a la IP que ho demana**, quan aquesta IP envia connexions a una seqüència concreta de ports (per exemple 7000 → 8000 → 9000). És com trucar a la porta amb un codi.

```mermaid
sequenceDiagram
    participant C as Client (Intranet)
    participant R as R-NCC (knockd)
    C->>R: SSH al port 22
    R--xC: Sense resposta (port tancat)
    C->>R: "Truca" 7000, 8000, 9000
    Note over R: knockd detecta la seqüència<br/>i obre el 22 per a la IP del client
    C->>R: SSH al port 22
    R-->>C: Connexió acceptada
    Note over R: Al cap de 30 s, es tanca<br/>(les connexions ja obertes continuen)
```

### 2.2 Configuració

```bash
sudo apt install -y knockd
```

`/etc/knockd.conf`:

```ini
[options]
    UseSyslog
    Interface = enp3s0                 # només escolta a la Intranet

[SSH]
    sequence      = 7000,8000,9000     # EXEMPLE: la seqüència real no es publica
    seq_timeout   = 5                  # cal fer la seqüència en menys de 5 s
    tcpflags      = syn
    start_command = /usr/sbin/iptables -I INPUT -s %IP% -p tcp --dport 22 -j ACCEPT
    cmd_timeout   = 30                 # al cap de 30 s...
    stop_command  = /usr/sbin/iptables -D INPUT -s %IP% -p tcp --dport 22 -j ACCEPT
```

`/etc/default/knockd`:

```bash
START_KNOCKD=1
KNOCKD_OPTS="-i enp3s0"
```

**Canvi al firewall** (`/etc/iptables-rules.sh`): treure la regla que obre el 22 a la Intranet. La de la xarxa de gestió (`enp1s0`) es manté, perquè si knockd falla no ens quedem sense accés al router.

```bash
# Abans:
# iptables -A INPUT -i enp3s0 -p tcp --dport 22 -j ACCEPT
# Després: cap regla fixa; l'obre knockd quan cal
```

```bash
sudo systemctl enable --now knockd
sudo bash /etc/iptables-rules.sh
```

> ℹ️ knockd escolta els paquets directament de la targeta de xarxa, per això detecta la seqüència encara que el firewall descarti (DROP) aquests ports.

### 2.3 Ús des d'un client Linux

```bash
sudo apt install -y knockd                          # inclou l'ordre "knock"
knock 172.29.99.233 7000 8000 9000 && ssh bchecker@172.29.99.233
```

### 2.4 Com ho comprovaríem

| Prova | Ordre | Resultat esperat |
| :--- | :--- | :--- |
| Port tancat sense trucar | `nmap -p 22 172.29.99.233` | `filtered` |
| Port obert després de trucar | `knock 172.29.99.233 7000 8000 9000 && nmap -p 22 172.29.99.233` | `open` |
| Registre de knockd | `sudo journalctl -u knockd` | Línies `OPEN SESAME` amb la IP del client |
| Es torna a tancar | Esperar 30 s i repetir el primer `nmap` | `filtered` |

### 2.5 Limitacions

- És **seguretat per ocultació**: no substitueix una contrasenya forta ni l'accés per clau. Per això es combina amb el *hardening* de SSH.
- Si algú captura el trànsit de la xarxa, pot veure la seqüència.

---

## 3. Honeypot SSH a la DMZ (Cowrie)

### 3.1 Idea

Un **honeypot** és un servei **fals** que sembla real. **Cowrie** simula un servidor SSH: deixa "entrar" l'atacant en una consola falsa i **enregistra tot el que fa** (usuaris i contrasenyes que prova, ordres que escriu, fitxers que intenta baixar). Ningú legítim s'hi hauria de connectar mai, així que **qualsevol connexió és sospitosa**.

L'aniríem a la DMZ, que és la zona que un atacant veuria primer.

### 3.2 On i com

- Contenidor `H-NCC` al servidor `S-NCC`, amb la imatge oficial `cowrie/cowrie` (escolta al port 2222).
- Es publica al **port 22 de la IP de la DMZ** (`172.29.88.10:22`), perquè sembli un SSH de debò. Per això, el SSH real del servidor ha d'escoltar **només a la targeta de gestió** (`ListenAddress` al `sshd_config`).
- En una **xarxa Docker pròpia** (`honeypot_net`), separada de `frontend_net` i `backend_net`: si algú trenca el honeypot, no pot arribar a la web ni a la BBDD.

```yaml
  h-ncc:
    image: cowrie/cowrie:latest
    container_name: H-NCC
    hostname: srv-backup          # un nom "llaminer" per a un atacant
    restart: always
    ports:
      - "172.29.88.10:22:2222"
    volumes:
      - cowrie_logs:/cowrie/cowrie-git/var/log/cowrie
    networks: [honeypot_net]
    mem_limit: 256m               # que no pugui esgotar la memòria del servidor

networks:
  honeypot_net:
    driver: bridge
```

> ⚠️ **No pot ser `internal: true`.** Ho vam aprendre al Sprint 2: en una xarxa interna, Docker no publica els ports. En lloc d'això, se li tallaria la sortida amb una regla a la cadena `DOCKER-USER` del servidor, perquè un atacant no el pugui fer servir per atacar altres equips:
>
> ```bash
> sudo iptables -I DOCKER-USER -s <subxarxa de honeypot_net> -m state --state NEW -j DROP
> ```

**Firewall del router:** per provar-lo des de la Intranet caldria permetre el port 22 cap a `172.29.88.10`.

### 3.3 Com ho comprovaríem

| Prova | Ordre | Resultat esperat |
| :--- | :--- | :--- |
| Connexió com a "atacant" des d'un client | `ssh root@172.29.88.10` i provar contrasenyes | Entra en una consola falsa |
| Ordres de l'atacant enregistrades | `docker exec H-NCC tail cowrie/cowrie-git/var/log/cowrie/cowrie.log` | Usuari, contrasenya i ordres escrites |
| El honeypot no surt enlloc | Des de la consola falsa, `wget` o `ping` | No funciona |
| La web i la BBDD continuen aïllades | `docker network inspect <projecte>_honeypot_net` | Només hi ha `H-NCC` |

### 3.4 Limitacions

- Un atacant expert pot detectar que és un Cowrie.
- Cal revisar els registres: un honeypot que ningú mira no serveix de res.

---

## 4. Proves de seguretat amb nmap

### 4.1 Idea

`nmap` escaneja una IP i diu quins ports estan **oberts** (hi ha un servei que respon), **tancats** (no hi ha servei) o **filtrats** (el firewall no respon). És la manera de comprovar **des de fora** que el firewall fa el que diem a la documentació, igual que ho faria un atacant.

### 4.2 Pla de proves

| # | Des d'on | Ordre | Resultat esperat | Per què |
| :-: | :--- | :--- | :--- | :--- |
| N1 | Client Linux (Intranet) | `sudo nmap -sS -p- 172.29.88.10` | Oberts: 21, 80, 443 (i 53). La resta, `filtered` | La Intranet només veu els serveis permesos |
| N2 | Client Linux | `sudo nmap -sU -p 53 172.29.88.10` | `53/udp open` | DNS accessible |
| N3 | Client Linux | `nmap -p 3306,9443 172.29.88.10` | `filtered` | La BBDD i Portainer no són accessibles |
| N4 | Client Linux | `nmap -sV -p 21,80,443 172.29.88.10` | Versions de vsftpd i nginx | Saber quina informació donem als atacants |
| N5 | Client Linux | `nmap 172.29.99.233` | Només el 22 (o cap, amb port knocking) | El router no ofereix res més |
| N6 | Servidor DMZ (`S-NCC`) | `nmap -sn 172.29.99.0/24` | Cap equip trobat | La DMZ no pot entrar a la Intranet |
| N7 | Xarxa de gestió | `nmap 172.29.88.233 172.29.99.233` | Només el 22 | Des de fora no s'arriba a res més |
| N8 | Client Linux | `nmap -p 22 172.29.88.10` (amb el honeypot) | `open` (Cowrie) | Comprovar que el honeypot és visible |

Cada prova es documentaria amb una captura i, si el resultat no és l'esperat, amb el canvi fet al firewall.

### 4.3 Ús responsable

Només escanegem **les nostres màquines**, dins del laboratori. Escanejar equips d'altres sense permís pot ser il·legal.

---

## 5. Fail2ban (intentat)

Es va intentar instal·lar `fail2ban` al servidor DMZ per bloquejar automàticament les IPs que fallen massa cops el login per SSH, però va fallar perquè el laboratori no tenia sortida a Internet (vegeu [02_router_i_servidor.md §3.8](02_router_i_servidor.md#38-fail2ban-intent)).

Configuració prevista (`/etc/fail2ban/jail.local`):

```ini
[sshd]
enabled  = true
maxretry = 5        # 5 intents fallits...
findtime = 10m      # ...en 10 minuts...
bantime  = 1h       # ...bloquegen la IP durant 1 hora
```

Comprovació: `sudo fail2ban-client status sshd` després de fallar 5 vegades des d'un client.

---

## 6. Ordre recomanat per implementar-ho

Si hi hagués temps, ho faríem en aquest ordre, de més a menys útil:

1. **Proves amb `nmap`** (N1–N7): no canvien res i demostren que el firewall funciona. Només cal que l'enllaç de la DMZ funcioni.
2. **Fail2ban**: poca configuració i protegeix contra atacs reals per força bruta.
3. **Port knocking**: millora el router, però cal anar amb compte de no quedar-se sense accés.
4. **Honeypot**: és el més complex i el que més manteniment necessita.

<!-- nav-bottom -->
---

⬅️ [Control de versions i pujades a producció](04_git.md) · [Manual d'usuari i configuració de clients](../05-clients/manual_usuari.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
