#!/usr/bin/env bash
# Persistent static address for the Kali VM on the isolated lab segment.
set -euo pipefail
sudo nmcli con add type ethernet ifname eth0 con-name LAN-FIRMA \
     ipv4.method manual ipv4.addresses 10.10.10.50/24 ipv4.dns 10.10.10.10
sudo nmcli con up LAN-FIRMA
ip -4 addr show eth0
