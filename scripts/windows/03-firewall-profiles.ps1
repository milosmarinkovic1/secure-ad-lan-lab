<#
.SYNOPSIS
  Default-deny inbound firewall with logging of blocked packets (DC01).
#>
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True `
  -DefaultInboundAction Block -DefaultOutboundAction Allow `
  -LogBlocked True -LogAllowed False `
  -LogFileName "%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log" `
  -LogMaxSizeKilobytes 16384
