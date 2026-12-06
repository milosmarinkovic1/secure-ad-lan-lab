# 4. Module E: DNS hardening (optional module)

The DNS server on the domain controller knows the names of all computers and services in the domain, so it is a rich source of information for an attacker. This module limits what the DNS server gives away to untrusted clients. It covers two things: **disabling recursion** and **disabling zone transfers**. Verification is done from Kali with `dig`.

## 4.1 Configuration

* **Recursion is disabled.** The server should answer only for its own zone `firma.local`, not resolve arbitrary external names on behalf of any client. An open recursive resolver can be abused in amplification attacks.
* **Zone transfer is disabled.** A zone transfer (AXFR) gives an attacker the list of every record in the domain with a single query.

```powershell
Set-DnsServerRecursion -Enable $false
Set-DnsServerPrimaryZone -Name "firma.local" -SecureSecondaries NoTransfer
```

Script: [`scripts/windows/05-dns-hardening.ps1`](../scripts/windows/05-dns-hardening.ps1)

The result was confirmed on the server: the zone `firma.local` does not allow transfers and recursion is off.

```powershell
Get-DnsServerZone -Name "firma.local" | Select-Object ZoneName, ZoneType, SecureSecondaries
Get-DnsServerRecursion | Select-Object Enable
```

![Zone and recursion state on DC01](images/42_dns_stanje.png)

## 4.2 Verification from Kali

| Test | Command | Result |
| --- | --- | --- |
| Zone transfer | `dig @10.10.10.10 firma.local axfr` | `Transfer failed` |
| Recursive query | `dig @10.10.10.10 example.com +time=3 +tries=1` | status `REFUSED`, "recursion requested but not available" |
| Legitimate query | `dig @10.10.10.10 dc01.firma.local +short` | `10.10.10.10` |

The `.local` warning in the output refers to multicast DNS and does not affect the result. The last test shows that the protection does not get in the way of normal use.

Script: [`scripts/kali/03-dns-checks.sh`](../scripts/kali/03-dns-checks.sh)

![Zone transfer refused](images/43_axfr_odbijen.png)
![Recursion refused](images/44_rekurzija.png)
![Internal lookup still works](images/45_interni_zapis.png)
