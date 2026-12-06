# 5. Problems encountered and fixes

Several errors came up during the build. They are recorded here because they show how security settings behave when configured wrongly.

| Problem | Cause | Fix |
| --- | --- | --- |
| Domain controller promotion stops | The DSRM password does not meet the complexity policy | A stronger DSRM password was used |
| `Add-ADGroupMember`: group does not exist | The group `GRP_Korisnici` had not been created yet | Group created, memberships completed |
| CMD/USB policy not applied | Wrong registry paths in GPO5 | GPO deleted and recreated through the GUI |
| GPO created but inactive | Wrong target OU when linking (`DC=local`) | Link added with `New-GPLink` |
| `Get-LocalGroupMember` does not exist | Windows 10 build 10240 lacks that cmdlet | `net localgroup Administrators` used instead |
| Private firewall profile not effective | Values written under `StandardProfile` | Corrected to `PrivateProfile` |
| `auditpol` shows only Success | The advanced audit extension was missing | GUID added to `gPCMachineExtensionNames` |
| `adm.sistem` locked out | PSO lockout threshold is 3 | `Unlock-ADAccount`; event 4740 recorded |
| Laptop freezes | Not enough RAM with two VMs | DC01 reduced to 2 GB |
| Kali loses its IP address | NetworkManager removes addresses set with `ip addr add` | Persistent `nmcli` connection |

Selected examples:

![DSRM password error](images/err-dsrm-password.png)
![Adding a member to a missing group](images/err-missing-group.png)
![Re-creating an existing GPO](images/err-gpo-exists.png)
![Wrong auditpol syntax](images/err-auditpol-syntax.png)
