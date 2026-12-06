<#
.SYNOPSIS
  Fine-Grained Password Policy (PSO) for the administrators group.
.NOTES
  Run on DC01 after the group GRP_Administratori exists.
#>
New-ADFineGrainedPasswordPolicy -Name "PSO_Administratori" -Precedence 10 `
  -MinPasswordLength 16 -ComplexityEnabled $true -PasswordHistoryCount 24 `
  -MaxPasswordAge "60.00:00:00" -MinPasswordAge "1.00:00:00" `
  -LockoutThreshold 3 -LockoutObservationWindow "00:30:00" `
  -LockoutDuration "00:30:00" -ReversibleEncryptionEnabled $false
Add-ADFineGrainedPasswordPolicySubject "PSO_Administratori" -Subjects "GRP_Administratori"

# Verify
Get-ADFineGrainedPasswordPolicy -Filter *
Get-ADUserResultantPasswordPolicy -Identity adm.sistem
