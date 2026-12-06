#!/usr/bin/env bash
# DNS hardening checks against the lab DNS server.
DNS=10.10.10.10
echo "== Zone transfer (expect: Transfer failed)";            dig @$DNS firma.local axfr
echo "== External name (expect: status REFUSED)";             dig @$DNS example.com +time=3 +tries=1
echo "== Legitimate internal query (expect: 10.10.10.10)";    dig @$DNS dc01.firma.local +short
