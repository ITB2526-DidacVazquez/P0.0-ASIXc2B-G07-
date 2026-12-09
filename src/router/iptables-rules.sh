#!/bin/bash
# ============================================================================
#  Firewall R-NCC  -  Projecte BChecker (Sprint 2)
# ----------------------------------------------------------------------------
#  ZONES:
#    enp1s0 = WAN / Internet / xarxa de gestio IsardVDI   (DHCP: 10.2.161.14)
#    enp2s0 = DMZ                                          (172.29.88.233/24)
#    enp3s0 = Intranet                                     (172.29.99.233/24)
#
#  POLITICA: denega tot per defecte (INPUT/FORWARD DROP), nomes s'obre el
#  transit explicitament autoritzat.
#
#  Us:      sudo /etc/iptables-rules.sh
#  Al boot: systemd unit iptables-rules.service (ExecStart=d'aquest script)
#  Backup:  al final es fa 'netfilter-persistent save' -> /etc/iptables/rules.v4
# ============================================================================

set -u

WAN="enp1s0"
DMZ="enp2s0"
LAN="enp3s0"

# 0) Enrutament IPv4 (persistent a /etc/sysctl.conf)
sysctl -w net.ipv4.ip_forward=1 >/dev/null 2>&1

# 1) Neteja de regles i cadenes d'usuari
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X

# 2) Politiques per defecte
iptables -P INPUT   DROP
iptables -P FORWARD DROP
iptables -P OUTPUT  ACCEPT

# 3) Loopback, connexions establertes i ICMP cap al router
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p icmp -j ACCEPT

# 4) Acces al propi router
#    4.1 SSH des de la Intranet (requisit del projecte)
iptables -A INPUT -i "$LAN" -p tcp --dport 22 -j ACCEPT
#    4.2 SSH des de la xarxa de gestio (administracio remota IsardVDI)
iptables -A INPUT -i "$WAN" -p tcp --dport 22 -j ACCEPT
#    4.3 DHCP (peticions dels clients de la Intranet)
iptables -A INPUT -i "$LAN" -p udp --dport 67 -j ACCEPT

# 5) FORWARD: connexions de retorn i ICMP entre zones permeses
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -i "$LAN" -p icmp -j ACCEPT
iptables -A FORWARD -i "$DMZ" -o "$WAN" -p icmp -j ACCEPT

# 6) Intranet -> DMZ  (nomes els serveis publicats pel servidor DMZ)
iptables -A FORWARD -i "$LAN" -o "$DMZ" -p udp --dport 53 -j ACCEPT
iptables -A FORWARD -i "$LAN" -o "$DMZ" -p tcp --dport 53 -j ACCEPT
iptables -A FORWARD -i "$LAN" -o "$DMZ" -p tcp --dport 80 -j ACCEPT
iptables -A FORWARD -i "$LAN" -o "$DMZ" -p tcp --dport 443 -j ACCEPT
iptables -A FORWARD -i "$LAN" -o "$DMZ" -p tcp --dport 21 -j ACCEPT
iptables -A FORWARD -i "$LAN" -o "$DMZ" -p tcp --dport 21000:21010 -j ACCEPT

# 7) Intranet -> Internet
iptables -A FORWARD -i "$LAN" -o "$WAN" -j ACCEPT

# 8) DMZ -> Internet  (apt, Cloudflare Tunnel, etc.)
iptables -A FORWARD -i "$DMZ" -o "$WAN" -j ACCEPT

# 9) Bloquejos explicits entre zones (la politica DROP ja ho impedeix,
#    pero aixi queda documentat i protegit davant de canvis futurs)
iptables -A FORWARD -i "$DMZ" -o "$LAN" -j DROP
iptables -A FORWARD -i "$WAN" -o "$LAN" -j DROP
iptables -A FORWARD -i "$WAN" -o "$DMZ" -j DROP

# 10) NAT: sortida a Internet per la WAN
iptables -t nat -A POSTROUTING -o "$WAN" -j MASQUERADE

# 11) Guardar copia persistent (netfilter-persistent)
if command -v netfilter-persistent >/dev/null 2>&1; then
    netfilter-persistent save >/dev/null 2>&1 || true
fi

echo "[OK] Firewall R-NCC aplicat."
