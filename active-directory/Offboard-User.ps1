param([Parameter(Mandatory)]$username)
Import-Module ActiveDirectory
$user=Get-ADUser -Filter "SamAccountName -eq '$username'"

    If($user -eq $Null){
        Write-Host ""
        Write-Host "User Not Found!"
        return
    }

    If($($user.DistinguishedName) -LIKE "*OU=Disabled Users*"){
    Write-Host ""
    Write-Host "$($User.name) is already disabled."
    return
    }

Write-Host ""
Write-Host Offboarding "$username in Process"

Disable-ADAccount -Identity $user
Write-Host ""
Write-Host Offboarding "$username has been disabled"
Write-Host ""

$groups=Get-ADPrincipalGroupMembership $user |Where-Object { $_.Name -ne "Domain Users" }

    foreach ($group in $groups) {
        Remove-ADGroupMember -Identity $group -Members $user -Confirm:$false
        Write-Host "$($user.name) has been removed from $($group.name)" -ForegroundColor Red
       
    }
Write-Host ""
$remaining=Get-ADPrincipalGroupMembership $user
Write-Host "$($user.name) is still in $($remaining.name)"

$today= Get-Date -Format "MM-dd-yyyy hh:mm tt"

Set-ADUser -Identity $user -Description "Disabled $today"
Write-Host "$($user.name) was disabled on $today"

Move-ADObject -Identity $user -TargetPath "OU=Disabled Users,DC=alexlab,DC=local"
Write-Host ""
Write-Host "$($user.name) has been moved to Disabled Users"