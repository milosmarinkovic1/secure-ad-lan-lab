#!/usr/bin/env bash
# SYN scan of the lab domain controller. Run once BEFORE the firewall rules and once AFTER.
# Only scan machines you own.
# usage: ./02-scan.sh before|after
set -euo pipefail
TARGET=10.10.10.10
case "${1:-}" in
  before) sudo nmap -Pn -sS "$TARGET" -oN ~/nmap_pre.txt ;;
  after)  sudo nmap -Pn -sS "$TARGET" -oN ~/nmap_posle.txt
          sudo nmap -Pn -sS -p 53,445,3389,5985 "$TARGET" ;;
  *) echo "usage: $0 before|after"; exit 1 ;;
esac
