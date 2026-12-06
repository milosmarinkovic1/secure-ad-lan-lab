# 6. Conclusions and limitations

## What was achieved

* A small domain environment was built, and a handful of well-chosen settings gave much better protection than the defaults.
* Eight GPOs are spread across OUs so that each type of user gets only the rights they need. A stricter PSO protects administrator accounts.
* Entering a wrong password repeatedly locks the account and leaves a record in the event log (event 4740).
* The firewall cut the attack surface of the domain controller from **12 open ports to one**, and blocked traffic is logged and can be analysed.
* The DNS server no longer hands out its zone and does not answer recursive queries from an untrusted client, while legitimate lookups still work.
* The errors that came up (wrong registry paths, a missing advanced-audit extension) show why the final state should always be verified with tools like `gpresult`, `auditpol` and `nmap`.

## Limitations

* It is a laboratory setup: isolated network, a small number of machines, a single domain controller with no redundancy.
* The firewall filters by source address. An attacker on the same segment could try to spoof the address of a trusted host; real protection needs authentication (for example IPsec) and network segmentation as well.
* Lab passwords and values are not meant for real use.

## Possible next steps

* time synchronisation across the domain
* SMB signing
* sending logs to a separate server (SIEM)
* a second domain controller and testing the policies in a multi-DC environment
* VLAN segmentation, intrusion detection and multi-factor authentication
* DNSSEC and rate limiting for DNS
