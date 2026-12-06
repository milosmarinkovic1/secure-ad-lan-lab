<#
.SYNOPSIS
  DNS hardening on DC01: no recursion, no zone transfers.
#>
Set-DnsServerRecursion -Enable $false
Set-DnsServerPrimaryZone -Name "firma.local" -SecureSecondaries NoTransfer

# Verify
Get-DnsServerZone -Name "firma.local" | Select-Object ZoneName, ZoneType, SecureSecondaries
Get-DnsServerRecursion | Select-Object Enable
