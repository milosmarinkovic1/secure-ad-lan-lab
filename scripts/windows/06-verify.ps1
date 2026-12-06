<#
.SYNOPSIS
  Checks used to verify policies and firewall state.
.NOTES
  Run the first block as the user you want to inspect, the others on DC01 / WS01.
#>
# Which policies are applied?
gpresult /r /scope user
gpresult /r /scope computer

# Restricted user: USB deny flag set by GPO5 (expect Deny_All = 1)
reg query "HKCU\Software\Policies\Microsoft\Windows\RemovableStorageDevices" /v Deny_All

# Local administrators (GPO8)
net localgroup Administrators

# Firewall state and rules
Get-NetFirewallProfile -PolicyStore ActiveStore | Select-Object Name, Enabled, DefaultInboundAction, LogBlocked
Get-NetFirewallRule -DisplayName "ZRM*" | Select-Object DisplayName, Enabled, Direction, Action

# Dropped packets from the Kali host
Select-String -Path "$env:SystemRoot\System32\LogFiles\Firewall\pfirewall.log" `
  -Pattern "DROP.*10.10.10.50.*10.10.10.10" | Select-Object -Last 8

# From WS01: allowed traffic to the domain controller
Test-NetConnection 10.10.10.10 -Port 3389
Test-NetConnection 10.10.10.10 -Port 445
