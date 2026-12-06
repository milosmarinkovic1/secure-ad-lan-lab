# 2. Module 1: Active Directory and Group Policy

Module 1 turns an empty network into a managed environment. The domain controller is installed and promoted, an organisational structure is created, and Group Policy Objects (GPOs) are defined for computers and users. The goal is the **principle of least privilege**: every kind of user gets only the rights needed for the job.

## 2.1 Domain and domain controller

On DC01 the AD DS role was installed and a new forest `firma.local` (NetBIOS name `FIRMA`) was created. DNS was installed together with the domain. The address of the server is set manually, without a gateway, and the server uses itself as DNS (see [network design](01-network-design.md)).

The Directory Services Restore Mode (DSRM) password must satisfy the complexity policy, which is why the first promotion attempt failed (see [troubleshooting](05-troubleshooting.md)).

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "firma.local" -DomainNetbiosName "FIRMA" `
    -InstallDns -SafeModeAdministratorPassword (Read-Host -AsSecureString)
```

Script: [`scripts/windows/01-install-adds.ps1`](../scripts/windows/01-install-adds.ps1)

## 2.2 Organisational units, users and groups

Four organisational units (OUs) were created in addition to the default *Domain Controllers* OU: `Administracija`, `Korisnici`, `Ograniceni_pristup` and `Racunari`. (The names are Serbian: administration, users, restricted access, computers.) Computers are kept apart from users because computer and user policies are applied independently.

![Organisational units](images/20_ou.png)

Three user accounts were created, each in its own OU and with its own group:

| Account | OU | Group | Purpose |
| --- | --- | --- | --- |
| `adm.sistem` | Administracija | `GRP_Administratori`, Domain Admins | System administration |
| `kor.standard` | Korisnici | `GRP_Korisnici` | Standard user |
| `kor.minimalni` | Ograniceni_pristup | `GRP_Ograniceni` | User with minimal rights |

![User accounts per OU](images/21_nalozi.png)
![Group membership](images/22_grupe.png)

## 2.3 Password and account lockout policy

The domain-wide password policy is applied through `GPO_Lozinka_Zakljucavanje`:

* minimum length 12 characters, complexity enabled
* password history 24, maximum age 42 days
* account lockout after 5 wrong attempts, for 15 minutes

![Password policy](images/24_gpo1.png)
![Lockout policy](images/24b_gpo1_lockout.png)

The effective values were checked with `net accounts /domain`.

![Effective domain policy](images/07_net_accounts.png)

### Fine-Grained Password Policy for administrators

Privileged accounts get a stricter policy through a Password Settings Object (PSO). It is linked to the group `GRP_Administratori` and takes precedence over the domain policy:

| Setting | Value |
| --- | --- |
| Precedence | 10 |
| Minimum length | 16 |
| Complexity | enabled |
| History / max age / min age | 24 / 60 days / 1 day |
| Lockout threshold | 3 wrong attempts |
| Lockout window / duration | 30 min / 30 min |

```powershell
New-ADFineGrainedPasswordPolicy -Name "PSO_Administratori" -Precedence 10 `
  -MinPasswordLength 16 -ComplexityEnabled $true -PasswordHistoryCount 24 `
  -MaxPasswordAge "60.00:00:00" -MinPasswordAge "1.00:00:00" `
  -LockoutThreshold 3 -LockoutObservationWindow "00:30:00" `
  -LockoutDuration "00:30:00" -ReversibleEncryptionEnabled $false
Add-ADFineGrainedPasswordPolicySubject "PSO_Administratori" -Subjects "GRP_Administratori"
```

Script: [`scripts/windows/02-create-pso.ps1`](../scripts/windows/02-create-pso.ps1). The resulting policy was verified with `Get-ADFineGrainedPasswordPolicy` and `Get-ADUserResultantPasswordPolicy`.

![PSO and resultant policy](images/32_pso.png)

The policy was confirmed by deliberately failing logins: `adm.sistem` was locked after the third failed attempt, and the domain controller logged **event 4740** with the name of the computer the attempts came from. The account was then unlocked with `Unlock-ADAccount`.

![Locked account message](images/account-locked-message.png)
![Event 4740](images/event-4740-lockout.png)

## 2.4 Overview of the Group Policy Objects

Eight GPOs were created, plus the built-in Default Domain Policy. They are linked either to the domain, or to a specific OU:

| ID | GPO | Linked to | Setting |
| --- | --- | --- | --- |
| GPO1 | `GPO_Lozinka_Zakljucavanje` | Domain | Min 12 characters, complexity, lockout 5/15/15 |
| GPO2 | `GPO_Revizija_Prijava` | Domain | Advanced audit: Logon, Success and Failure |
| GPO3 | `GPO_Iskljuci_LLMNR` | Domain | LLMNR disabled (`EnableMulticast = 0`) |
| GPO4 | `GPO_Zakljucavanje_Sesije` | OU Korisnici | Screen saver after 300 s, password protected |
| GPO5 | `GPO_Ograniceni_USB_TaskMgr_CMD` | OU Ograniceni_pristup | Block USB storage, Task Manager and command prompt |
| GPO6 | `GPO_Firewall_Klijent` | OU Racunari | Firewall on in all profiles, inbound blocked |
| GPO7 | `GPO_RDP_Samo_Admin` | OU Racunari | RDP enabled, logon via RDP only for `GRP_Administratori` |
| GPO8 | `GPO_Lokalni_Administratori` | OU Racunari | Restricted Groups: local admins = Administrator, Domain Admins, `GRP_Administratori` |

![GPMC overview](images/23_gpmc.png)

## 2.5 The individual policies

### GPO2: logon auditing

The policy turns on advanced auditing of the *Logon* subcategory for success and failure. For advanced audit settings to win over the legacy ones, the setting "Audit: Force audit policy subcategory settings" has to be enabled.

![Audit Logon](images/25_gpo2.png)
![Audit subcategory override](images/25b_gpo2_override.png)

### GPO3: disable LLMNR

LLMNR is a multicast name resolution protocol. An attacker on the same segment can answer its queries and capture user hashes, so it is disabled with "Turn off multicast name resolution".

![LLMNR disabled](images/26_gpo3.png)

### GPO4: session lock

Standard users get a screen saver with a timeout and password protection.

![Screen saver](images/27_gpo4.png)

### GPO5: restrictions for the minimal-rights user

The policy blocks the command prompt, Task Manager and all removable storage classes.

![Block CMD](images/28_gpo5_cmd.png)
![Block Task Manager](images/28_gpo5_taskmgr.png)
![Block USB](images/28_gpo5_usb.png)

### GPO6: firewall on clients

The same firewall profile settings are pushed centrally to computers in the OU `Racunari` (see [module 2](03-module2-firewall.md)).

![GPO6 firewall](images/29_gpo6.png)

### GPO7: remote access (RDP)

RDP is enabled with "Allow users to connect remotely by using Remote Desktop Services", and the logon right through Remote Desktop Services is given only to `FIRMA\GRP_Administratori`.

![RDP enabled](images/30_gpo7_rdp_uklju_en_RDP.png)
![RDP logon right](images/30_gpo7_prava_ko_sme_da_se_prijavi.png)

### GPO8: local administrators

With Restricted Groups the membership of the local *Administrators* group is reduced to three predefined members. Everyone else is removed each time the policy is applied.

![Restricted Groups](images/31_gpo8_lista_i_clanovi.png)

## 2.6 Joining the workstation to the domain

WS01 was joined to the domain and placed in the OU `Racunari`. After joining, connectivity to the controller and name resolution of the domain were checked.

![Domain join check](images/17_domen_ping.png)

## 2.7 Verifying policy application

### Computer policies on WS01

`gpresult /r /scope computer` shows that the computer object `CN=WS01,OU=Racunari` received six GPOs.

![gpresult, computer, 1](images/01_gpresult_racunar1.png)
![gpresult, computer, 2](images/01_gpresult_racunar2.png)

Their effects were confirmed with registry queries and tools:

* local administrators are limited to three allowed members
* the firewall is enabled in all three profiles with inbound traffic blocked
* LLMNR is disabled (`EnableMulticast = 0`)
* RDP is enabled (`fDenyTSConnections = 0`)
* advanced audit records both successful and failed logons

![Local administrators](images/02_lokalni_admini.png)
![Firewall profiles on WS01](images/03_firewall.png)
![LLMNR registry](images/04_llmnr.png)
![RDP registry](images/05_rdp.png)
![auditpol Logon](images/06_audit.png)

### Standard user (`kor.standard`)

The user is in the OU Korisnici, so only `GPO_Zakljucavanje_Sesije` applies. The registry confirms that the screen saver is active, password protected, and starts after 300 seconds.

![Standard user gpresult 1](images/08_gpresult_standard1.png)
![Standard user gpresult 2](images/08_gpresult_standard2.png)
![Screen saver registry](images/09_screensaver.png)

### Minimal-rights user (`kor.minimalni`)

The user is in the OU Ograniceni_pristup and receives `GPO_Ograniceni_USB_TaskMgr_CMD`. Each restriction was tested separately:

* the command prompt reports that it was disabled by the administrator
* Task Manager does not open
* the USB drive shows up, but opening it gives *Access is denied*
* the registry value `Deny_All = 1` is visible

![Minimal user gpresult 1](images/11_gpresult_minimalni1.png)
![Minimal user gpresult 2](images/11_gpresult_minimalni2.png)
![CMD blocked](images/12_cmd.png)
![Task Manager blocked](images/13_taskmgr.png)
![USB access denied](images/14_usb.png)
![USB registry value](images/14_usb2.png)
