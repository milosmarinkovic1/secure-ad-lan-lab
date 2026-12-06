# 3. Module 2: Firewall and verification with Kali

The second module protects the domain controller itself at the network layer. In its default state a domain controller exposes many services to every machine on the segment. The approach here is **default deny**: all inbound traffic is blocked, and exceptions are opened only for necessary services and trusted addresses. Effectiveness is measured by scanning from Kali Linux.

## 3.1 Kali setup and the "before" scan

Kali is attached to the same segment with the address 10.10.10.50/24. The network configuration is stored in NetworkManager (`nmcli`) so that it survives a restart. Before any rule was introduced, a SYN scan of the domain controller found **12 open ports**: 53, 88, 135, 139, 389, 445, 464, 593, 636, 3268, 3269 and 5985.

```bash
sudo nmcli con add type ethernet ifname eth0 con-name LAN-FIRMA \
     ipv4.method manual ipv4.addresses 10.10.10.50/24 ipv4.dns 10.10.10.10
sudo nmap -Pn -sS 10.10.10.10 -oN ~/nmap_pre.txt
```

Scripts: [`scripts/kali/01-network.sh`](../scripts/kali/01-network.sh), [`scripts/kali/02-scan.sh`](../scripts/kali/02-scan.sh)

![Kali network configuration](images/38_kali_ping.png)
![Scan before the rules: 12 open ports](images/33_nmap_pre.png)

## 3.2 Firewall configuration

Windows Defender Firewall is enabled in all three profiles (Domain, Private, Public). Inbound traffic is blocked by default, outbound is allowed, and blocked packets are logged to `pfirewall.log`.

```powershell
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True `
  -DefaultInboundAction Block -DefaultOutboundAction Allow `
  -LogBlocked True -LogAllowed False `
  -LogFileName "%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log" `
  -LogMaxSizeKilobytes 16384
```

Four rules were then added. The built-in rules for AD, SMB and remote management were narrowed to the addresses 10.10.10.20, 10.10.10.10 and 127.0.0.1.

| Rule | Direction | Protocol / port | Allowed source |
| --- | --- | --- | --- |
| ZRM Dozvoli DNS UDP | Inbound | UDP 53 | Addresses of the segment |
| ZRM Dozvoli DNS TCP | Inbound | TCP 53 | Addresses of the segment |
| ZRM Dozvoli ICMP echo | Inbound | ICMPv4 echo request | 10.10.10.0/24 |
| ZRM Dozvoli RDP samo WS01 | Inbound | TCP 3389 | 10.10.10.20 |
| Built-in rules (AD, SMB, WinRM) | Inbound | built-in ports | 10.10.10.20, 10.10.10.10, 127.0.0.1 |

(The rule names are Serbian: "ZRM allow DNS/ICMP echo/RDP only WS01".)

```powershell
New-NetFirewallRule -DisplayName "ZRM Dozvoli RDP samo WS01" -Direction Inbound `
  -Protocol TCP -LocalPort 3389 -RemoteAddress 10.10.10.20 -Action Allow
New-NetFirewallRule -DisplayName "ZRM Dozvoli ICMP echo" -Direction Inbound `
  -Protocol ICMPv4 -IcmpType 8 -RemoteAddress 10.10.10.0/24 -Action Allow
```

Scripts: [`03-firewall-profiles.ps1`](../scripts/windows/03-firewall-profiles.ps1), [`04-firewall-rules.ps1`](../scripts/windows/04-firewall-rules.ps1)

The state was checked with `Get-NetFirewallProfile`, and the rules in the graphical tool.

![Firewall profiles on DC01](images/34_fw_profili.png)
![DNS and ICMP rules](images/35_fw_dozvole.png)
![All four ZRM rules, including RDP only from WS01](images/37_fw_rdp.png)
![Logging settings in the GUI](images/winFW.png)

The same profile settings are pushed centrally through `GPO_Firewall_Klijent`, so workstations get the protection too.

![GPO6 firewall](images/29_gpo6.png)

## 3.3 Verification after the rules

After the rules were applied the scan was repeated. Only port 53 is open, and all others show as `filtered`.

| Port | Service | Before | After |
| --- | --- | --- | --- |
| 53/tcp | DNS | open | open |
| 88/tcp | Kerberos | open | filtered |
| 135/tcp | RPC | open | filtered |
| 139/tcp, 445/tcp | NetBIOS, SMB | open | filtered |
| 389/tcp, 636/tcp | LDAP, LDAPS | open | filtered |
| 464/tcp, 593/tcp | Kpasswd, RPC over HTTP | open | filtered |
| 3268/tcp, 3269/tcp | Global Catalog | open | filtered |
| 5985/tcp | WinRM | open | filtered |

![Scan after the rules: only port 53 open](images/36_nmap_posle.png)

A targeted scan of ports 53, 445, 3389 and 5985 gives the same result:

```bash
sudo nmap -Pn -sS -p 53,445,3389,5985 10.10.10.10
```

![Targeted scan](images/39_nmap_admin_portovi.png)

The allowed traffic still works: from the trusted workstation WS01 (10.10.10.20) ports 3389 and 445 on DC01 are reachable (`Test-NetConnection`), and ping from Kali is allowed by the ICMP rule.

![Allowed ports from WS01](images/41_ws01_dozvoljeno.png)

**What `filtered` means.** In an `nmap` SYN scan, `open` means a service answered, `closed` means the host answered that the port is closed, and `filtered` means the packet was dropped with no answer, which is what a firewall does.

## 3.4 Log of dropped traffic

Every blocked packet is written to `pfirewall.log`. The excerpt below shows the scan from Kali (10.10.10.50) to ports 3389, 445 and 5985 on DC01: action `DROP`, protocol TCP, and flag `S` marks the initial SYN packet.

```
2026-11-29 15:12:43 DROP TCP 10.10.10.50 10.10.10.10 48192 3389 44 S ... RECEIVE
2026-11-29 15:12:43 DROP TCP 10.10.10.50 10.10.10.10 48192 445 44 S ... RECEIVE
2026-11-29 15:12:43 DROP TCP 10.10.10.50 10.10.10.10 48192 5985 44 S ... RECEIVE
```

The three-hour difference between the log time on DC01 and the clock on Kali comes from the machines being in different time zones, and is not a fault.

```powershell
Select-String -Path "$env:SystemRoot\System32\LogFiles\Firewall\pfirewall.log" `
  -Pattern "DROP.*10.10.10.50.*10.10.10.10" | Select-Object -Last 8
```

![Dropped packets in the log](images/40_fw_log.png)
