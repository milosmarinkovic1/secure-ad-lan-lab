# 1. Network design

The whole project runs on one laptop with 8 GB of RAM, so the machines are planned so that **at most two are running at any time**. All virtual machines are attached to the same isolated segment, which keeps the experiment away from any real network.

## 1.1 Topology

The network consists of three virtual machines in VirtualBox **Internal Network** mode, named `LAN-FIRMA`. The segment has no uplink, no DHCP server and no default gateway, so every address is static.

* **DC01** is the domain controller. It provides Active Directory, DNS and Group Policy.
* **WS01** is a workstation that is a member of the domain.
* **Kali** is an untrusted client on the same segment. It is used to check whether the protection actually works.

![Network topology](images/network-topology.png)

## 1.2 Addressing plan

| Machine | Role | Operating system | IPv4 / mask | DNS server | RAM |
| --- | --- | --- | --- | --- | --- |
| DC01 | Domain controller, DNS | Windows Server 2022 | 10.10.10.10 / 24 | 127.0.0.1 | 2 GB |
| WS01 | Domain workstation | Windows 10 Education | 10.10.10.20 / 24 | 10.10.10.10 | 2 GB |
| Kali | Attacker / verification | Kali Linux | 10.10.10.50 / 24 | 10.10.10.10 | 2 GB |

The domain controller is also the DNS server for the whole segment, so the other machines use it for name resolution. Active Directory depends on DNS, which is why DNS hardening (module E) matters.

## 1.3 Work phases

Because of the memory limit the work is split into two phases:

| Phase | Running VMs | Content |
| --- | --- | --- |
| 1 | DC01 + WS01 | Build the domain, create Group Policy, join WS01, verify policy application for three kinds of user |
| 2 | DC01 + Kali | Firewall on DC01, scans from Kali before and after, blocked-traffic log, DNS hardening |

DC01 runs in both phases because it provides the domain services.

## 1.4 Domain controller network configuration

DC01 has a manually configured address, no gateway, and uses itself as DNS server.

![DC01 ipconfig](images/18_dc_ipconfig.png)
![DC01 DNS address and subnet mask](images/18_dc_ipconfig2.png)

After promotion, the domain name and the key services (NTDS, DNS, Netlogon, Kdc) were checked.

![Domain and services on DC01](images/19_dc_servisi.png)
