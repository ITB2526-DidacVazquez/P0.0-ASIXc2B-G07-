# 💻 Manual d'usuari i configuració de clients

<!-- nav-top -->
> 🏠 [Inici](../../README.md) · 📚 [Documentació](../README.md) · 💻 [Clients](README.md)  
> ⬅️ [Millores de seguretat: proposta (no implementada)](../04-desplegament/05_seguretat_proposta.md) · [Pla de prevenció de riscos laborals i tècnics](../06-riscos/pla_riscos.md) ➡️
<!-- /nav-top -->

> Configuració dels dos clients de la Intranet (Linux i Windows) i com accedir a cada servei.

## Índex

1. [Clients](#1-clients)
2. [Configuració de xarxa](#2-configuració-de-xarxa)
3. [Accés als serveis](#3-accés-als-serveis)
4. [Comprovacions ràpides](#4-comprovacions-ràpides)
5. [Problemes freqüents](#5-problemes-freqüents)

---

## 1. Clients

| Equip | SO | Xarxa | IP | Usuari |
| :--- | :--- | :--- | :--- | :--- |
| `Client-Lin` | Ubuntu 24.04 Desktop | Intranet | `172.29.99.11` (fixa) o DHCP | `bchecker` / `bchecker121` |
| `Client-Win` | Windows 10/11 | Intranet | `172.29.99.12` (fixa) o DHCP | `bchecker` / `bchecker121` |

> ⚠️ Els clients només han de tenir la targeta `ASIXc2-ITB3` (Intranet). Cal treure la xarxa `Default` a IsardVDI.

## 2. Configuració de xarxa

### 2.1 Opció A – IP fixa

**Linux** (`/etc/netplan/99-static.yaml`, interfície `enp1s0`):

```yaml
network:
  version: 2
  ethernets:
    enp1s0:
      addresses: [172.29.99.11/24]
      routes:
        - to: default
          via: 172.29.99.233
      nameservers:
        addresses: [172.29.88.10]
        search: [bchecker.cat]
```

```bash
sudo chmod 600 /etc/netplan/*.yaml
sudo netplan apply
```

**Windows** (PowerShell com a Administrador):

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 172.29.99.12 -PrefixLength 24 -DefaultGateway 172.29.99.233
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses ("172.29.88.10")
```

### 2.2 Opció B – DHCP

**Linux:**

```yaml
network:
  version: 2
  ethernets:
    enp1s0:
      dhcp4: true
```

**Windows:**

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
ipconfig /renew
```

**Opció recomanada a la v3:** el router `R-NCC` reparteix la configuració per DHCP (`isc-dhcp-server`). El client rebrà una IP entre `172.29.99.100` i `172.29.99.200`, gateway `172.29.99.233` i DNS `172.29.88.10`.

## 3. Accés als serveis

Usuari per a tots els serveis: **`bchecker`** / **`bchecker121`**.

| Servei | Adreça | Linux | Windows |
| :--- | :--- | :--- | :--- |
| Aplicació web | `http://www.bchecker.cat` | Firefox | Edge / Chrome |
| SSH al servidor web | `www.bchecker.cat` | `ssh bchecker@www.bchecker.cat` | `ssh bchecker@www.bchecker.cat` (PowerShell) o PuTTY |
| FTP | `ftp://bchecker.cat` | `ftp bchecker.cat` o FileZilla | FileZilla / Explorador de fitxers |
| Base de dades | No accessible des dels clients (xarxa interna de Docker) | Les dades es consulten a l'aplicació web | — |
| Portainer (administradors) | `https://172.29.88.10:9443` des del servidor | No accessible des de la Intranet (bloquejat pel firewall) | — |

### Ús de l'aplicació web

1. Obre `http://www.bchecker.cat`.
2. Es mostra el llistat d'**equipaments d'educació de Barcelona** (nom, adreça, districte i contacte).
3. Escriu part del nom al camp de cerca i prem **Cercar** per filtrar.

### Ús de l'FTP amb FileZilla

| Camp | Valor |
| :--- | :--- |
| Servidor | `bchecker.cat` |
| Usuari | `bchecker` |
| Contrasenya | `bchecker121` |
| Port | `21` |
| Mode | Passiu |

## 4. Comprovacions ràpides

| Comprovació | Linux | Windows | Resultat esperat |
| :--- | :--- | :--- | :--- |
| IP rebuda | `ip a show enp1s0` | `ipconfig` | IP de la Intranet |
| Gateway | `ip route` | `route print` | `default via 172.29.99.233` |
| Router | `ping -c 3 r` | `ping r` | Respon `172.29.99.233` |
| DNS | `dig r-ncc.bchecker.cat +short` | `nslookup r-ncc.bchecker.cat` | `172.29.99.233` |
| Web | `curl -I http://www.bchecker.cat` | Obrir al navegador | `200 OK` |
| Internet | `ping -c 3 8.8.8.8` | `ping 8.8.8.8` | Respon (via NAT) |

## 5. Problemes freqüents

| Símptoma | Causa probable | Solució |
| :--- | :--- | :--- |
| Hi ha Internet però no es veuen els serveis | El client té la xarxa `Default` d'IsardVDI i surt per una altra ruta | Treure la targeta `Default` a IsardVDI |
| `ping` per IP funciona però per nom no | DNS mal configurat | Comprovar que el DNS és `172.29.88.10` |
| No s'obté IP per DHCP | Servei DHCP aturat a `R-NCC` | `sudo systemctl status isc-dhcp-server` al router |
| L'FTP connecta però no llista fitxers | Mode actiu bloquejat | Activar el mode **passiu** al client |
| Windows no respon al `ping` | El tallafoc de Windows bloqueja ICMP | Permetre "Eco ICMPv4" al Windows Defender Firewall |

<!-- nav-bottom -->
---

⬅️ [Millores de seguretat: proposta (no implementada)](../04-desplegament/05_seguretat_proposta.md) · [Pla de prevenció de riscos laborals i tècnics](../06-riscos/pla_riscos.md) ➡️ · ⬆️ [Tornar a dalt](#índex) · 🏠 [Inici](../../README.md)
<!-- /nav-bottom -->
