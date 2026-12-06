<#
.SYNOPSIS
  Install AD DS and promote DC01 to the first domain controller of firma.local.
.NOTES
  Run in an elevated PowerShell on DC01 (Windows Server 2022).
  The DSRM password must satisfy the complexity policy.
#>
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "firma.local" -DomainNetbiosName "FIRMA" `
    -InstallDns -SafeModeAdministratorPassword (Read-Host -AsSecureString)
