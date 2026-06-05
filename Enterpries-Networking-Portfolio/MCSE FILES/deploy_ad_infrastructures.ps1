<#
.SYNOPSIS
    Automates the provisioning of Enterprise Active Directory OU structures,
    security groups, and test user identities for a corporate network.
.DESCRIPTION
    This script acts as Infrastructure-as-Code (IaC) to ensure consistent 
    Active Directory deployments across hybrid environments.
#>

Import-Module ActiveDirectory

Write-Host "Initializing Enterprise Active Directory Provisioning Script..." -ForegroundColor Cyan

# 1. Define Corporate Organizational Units (OUs)
$OUs = @(
    "OU=Corporate_HQ,DC=enterprise,DC=local",
    "OU=Engineering,OU=Corporate_HQ,DC=enterprise,DC=local",
    "OU=Finance,OU=Corporate_HQ,DC=enterprise,DC=local",
    "OU=IT_Admins,OU=Corporate_HQ,DC=enterprise,DC=local"
)

foreach ($OU in $OUs) {
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$OU'")) {
        New-ADOrganizationalUnit -Name ($OU -split ',')[0].Replace("OU=","") -Path ($OU -split ',',2)[1] -ProtectedFromAccidentalDeletion $true
        Write-Host "Successfully Created OU: $OU" -ForegroundColor Green
    }
}

# 2. Provision Global Security Groups (RBAC - Role Based Access Control)
$Groups = @("GG_Engineering_ReadWrite", "GG_Finance_Access", "GG_IT_Tier1_Support")

foreach ($Group in $Groups) {
    if (-not (Get-ADGroup -Filter "Name -eq '$Group'")) {
        New-ADGroup -Name $Group -GroupScope Global -GroupCategory Security -Path "OU=IT_Admins,OU=Corporate_HQ,DC=enterprise,DC=local"
        Write-Host "Created Security Group: $Group" -ForegroundColor Green
    }
}

# 3. Batch Provision User Identities with Restrictive Parameters
$UserTemplate = @{
    Path = "OU=Engineering,OU=Corporate_HQ,DC=enterprise,DC=local"
    AccountPassword = (ConvertFrom-SecureString (ConvertTo-SecureString "TempP@ssword123!" -AsPlainText -Force))
    Enabled = $true
    ChangePasswordAtLogon = $true
}

New-ADUser -Name "John Doe" -SamAccountName "jdoe" -UserPrincipalName "jdoe@enterprise.local" @UserTemplate
Add-ADGroupMember -Identity "GG_Engineering_ReadWrite" -Members "jdoe"

Write-Host "Active Directory Deployment Script Completed Successfully." -ForegroundColor Secure