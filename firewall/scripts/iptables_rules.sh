#!/usr/bin/env bash
#
# iptables_rules.sh
# Default-deny stateful host firewall, reconstructed from the Firewall Lab (CIT 20300).
# Strategy: drop everything by default, then explicitly allow only the traffic we need.
#
# Run as root:  sudo ./iptables_rules.sh
#
set -euo pipefail

echo "[*] Setting default policies to DROP (deny by default)..."
iptables  -P INPUT   DROP
iptables  -P OUTPUT  DROP
iptables  -P FORWARD DROP

# Do the same for IPv6 so it can't be used to bypass the IPv4 rules.
ip6tables -P INPUT   DROP
ip6tables -P OUTPUT  DROP
ip6tables -P FORWARD DROP

echo "[*] Allowing required services (DNS, HTTP, HTTPS, SSH, ICMP, dev server 8080)..."
# DNS
iptables -A OUTPUT -p udp --dport 53  -j ACCEPT
iptables -A INPUT  -p udp --sport 53  -j ACCEPT
# HTTP
iptables -A OUTPUT -p tcp --dport 80  -j ACCEPT
iptables -A INPUT  -p tcp --sport 80  -j ACCEPT
# HTTPS
iptables -A OUTPUT -p tcp --dport 443 -j ACCEPT
iptables -A INPUT  -p tcp --sport 443 -j ACCEPT
# SSH (restrict source in production: -s <trusted_host_ip>)
iptables -A INPUT  -p tcp --dport 22  -j ACCEPT
iptables -A OUTPUT -p tcp --sport 22  -j ACCEPT
# ICMP echo (ping)
iptables -A INPUT  -p icmp --icmp-type echo-request -j ACCEPT
iptables -A OUTPUT -p icmp --icmp-type echo-reply   -j ACCEPT
# Python test web server on 8080
iptables -A INPUT  -p tcp --dport 8080 -j ACCEPT
iptables -A OUTPUT -p tcp --sport 8080 -j ACCEPT

echo "[*] Allowing traffic for already-established / related connections..."
iptables -A INPUT  -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A OUTPUT -m state --state RELATED,ESTABLISHED -j ACCEPT

echo "[*] Final ruleset:"
iptables -vnL --line-numbers
