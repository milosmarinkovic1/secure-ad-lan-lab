<#
.SYNOPSIS
  Allow rules added on DC01. Rule display names are Serbian ("ZRM Dozvoli ..." = "ZRM allow ...").
.NOTES
  The RDP and ICMP rules are taken from the project documentation.
  The two DNS rules (UDP and TCP 53) were created the same way; the remote address
  below (the lab subnet) follows the documentation table and should be adjusted
  to match your own rules if they differ.
  The built-in rules for AD, SMB and WinRM were additionally restricted to
  10.10.10.20, 10.10.10.10 and 127.0.0.1 (done in the firewall console, not in this script).
#>
New-NetFirewallRule -DisplayName "ZRM Dozvoli RDP samo WS01" -Direction Inbound `
  -Protocol TCP -LocalPort 3389 -RemoteAddress 10.10.10.20 -Action Allow
New-NetFirewallRule -DisplayName "ZRM Dozvoli ICMP echo" -Direction Inbound `
  -Protocol ICMPv4 -IcmpType 8 -RemoteAddress 10.10.10.0/24 -Action Allow
New-NetFirewallRule -DisplayName "ZRM Dozvoli DNS UDP" -Direction Inbound `
  -Protocol UDP -LocalPort 53 -RemoteAddress 10.10.10.0/24 -Action Allow
New-NetFirewallRule -DisplayName "ZRM Dozvoli DNS TCP" -Direction Inbound `
  -Protocol TCP -LocalPort 53 -RemoteAddress 10.10.10.0/24 -Action Allow
