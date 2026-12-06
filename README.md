# Securing a Small Business LAN: Active Directory, Group Policy, Firewall and DNS Hardening

A hands-on network security lab built on a virtualised Windows domain. It shows how a small company network can be hardened with tools that ship with Windows Server, and how the result is verified by attacking it from Kali Linux.

> University project for the course *Network Security (ZRM)*, Singidunum University, academic year 2026/2027.

![Network topology](docs/images/network-topology.png)

## What this project demonstrates

| Area | What was built | How it was verified |
| --- | --- | --- |
| **Identity and access** | Active Directory domain `firma.local`, 4 OUs, 3 role-based accounts, security groups | `gpresult`, `net localgroup`, login tests per role |
| **Group Policy** | 8 GPOs (password and lockout, audit, LLMNR off, screen lock, USB/CMD/Task Manager block, firewall, RDP, local admins) plus a Fine-Grained Password Policy for admins | `gpresult /r`, `reg query`, `auditpol`, event 4740 |
| **Network firewall** | Default-deny inbound firewall on the domain controller, 4 allow rules, built-in rules narrowed to trusted hosts, blocked-packet logging | `nmap` from Kali before and after, `pfirewall.log` DROP entries |
| **DNS hardening** | Zone transfer disabled, recursion disabled | `dig axfr`, `dig` for an external name, legitimate lookup still works |

### Headline result

| | Open TCP ports on the domain controller |
| --- | --- |
| Before the firewall rules | **12** (53, 88, 135, 139, 389, 445, 464, 593, 636, 3268, 3269, 5985) |
| After | **1** (53/tcp, DNS). 445, 3389 and 5985 show as `filtered` |

The scan from the untrusted Kali host is also visible in the firewall log as `DROP` entries to ports 3389, 445 and 5985, while the trusted workstation (10.10.10.20) can still reach 3389 and 445.

![nmap before](docs/images/33_nmap_pre.png)
![nmap after](docs/images/36_nmap_posle.png)

## Lab environment

| VM | Role | OS | IPv4 | RAM |
| --- | --- | --- | --- | --- |
| DC01 | Domain controller, DNS | Windows Server 2022 | 10.10.10.10/24 | 2 GB |
| WS01 | Domain workstation | Windows 10 Education | 10.10.10.20/24 | 2 GB |
| Kali | Untrusted client / attacker | Kali Linux | 10.10.10.50/24 | 2 GB |

* Hypervisor: VirtualBox, **Internal Network** `LAN-FIRMA` (no internet, no gateway, static addresses).
* The host has 8 GB of RAM, so the work is split in two phases with two VMs running at a time: DC01 + WS01 for the domain and policies, DC01 + Kali for the firewall and DNS tests.

## Documentation

The full write-up, with screenshots, is in [`docs/`](docs/):

1. [Network design](docs/01-network-design.md) - topology, addressing, phases
2. [Module 1: Active Directory and Group Policy](docs/02-module1-active-directory-gpo.md)
3. [Module 2: Firewall and verification with Kali](docs/03-module2-firewall.md)
4. [Module E: DNS hardening](docs/04-module-e-dns-security.md)
5. [Problems encountered and fixes](docs/05-troubleshooting.md)
6. [Conclusions and limitations](docs/06-conclusions.md)

## Repository layout

```
.
├── README.md
├── docs/                      # write-up and screenshots (docs/images)
├── scripts/
│   ├── windows/               # PowerShell used on DC01 (AD DS, PSO, firewall, DNS, checks)
│   └── kali/                  # shell commands used from Kali (network, scans, DNS checks)
└── LICENSE
```

## Reproducing the lab

1. Create three VMs and attach all NICs to the same VirtualBox Internal Network (`LAN-FIRMA`).
2. Give them the static addresses above. DC01 uses itself as DNS, WS01 and Kali point to 10.10.10.10.
3. On DC01 run [`scripts/windows/01-install-adds.ps1`](scripts/windows/01-install-adds.ps1) and create the OUs, users and groups described in [Module 1](docs/02-module1-active-directory-gpo.md).
4. Create and link the GPOs from the table in the docs (via GPMC), then the PSO with [`02-create-pso.ps1`](scripts/windows/02-create-pso.ps1).
5. Join WS01 to the domain and move it to the OU `Racunari`.
6. On Kali run [`scripts/kali/01-network.sh`](scripts/kali/01-network.sh) and [`02-scan.sh`](scripts/kali/02-scan.sh) to get the "before" scan.
7. On DC01 run [`03-firewall-profiles.ps1`](scripts/windows/03-firewall-profiles.ps1) and [`04-firewall-rules.ps1`](scripts/windows/04-firewall-rules.ps1), then the "after" scan.
8. Apply DNS hardening with [`05-dns-hardening.ps1`](scripts/windows/05-dns-hardening.ps1) and test with [`03-dns-checks.sh`](scripts/kali/03-dns-checks.sh). The checks used throughout the lab are collected in [`06-verify.ps1`](scripts/windows/06-verify.ps1).

> The GPO settings were configured in the Group Policy Management console; their exact values are listed in the documentation and shown in the screenshots. The scripts cover the parts that were done from the command line.

## Security notes

* This is an **isolated lab**. Passwords, usernames and addresses are lab values and must not be reused anywhere real.
* The scanning and DNS queries in this repository are meant to be run only against the lab machines you own.
* No credentials are stored in this repository.

## Limitations and next steps

Single domain controller, a small number of hosts, and address-based firewall rules (which an attacker on the same segment could try to spoof). Sensible next steps are time synchronisation, SMB signing, a second domain controller, centralised logging and network segmentation. See [Conclusions](docs/06-conclusions.md).

## Author

Miloš Marinković

## License

Released under the MIT License, see [`LICENSE`](LICENSE).
