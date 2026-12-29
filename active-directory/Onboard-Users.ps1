Import-Module ActiveDirectory
$domain = "alexlab.local"
$ou = "OU=Staff,DC=alexlab,DC=local"
$tempPw = Read-Host -Prompt "Temporary password for new users" -AsSecureString
Import-Csv "C:\Scripts\new_hires.csv" | ForEach-Object {
$sam = ($_.First.Substring(0,1) + $_.Last).ToLower()
if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
Write-Warning "$sam already exists - skipping"
return
}
New-ADUser -Name "$($_.First) $($_.Last)" -GivenName $_.First -Surname $_.Last `
-SamAccountName $sam -UserPrincipalName "$sam@$domain" `
-Department $_.Department -Title $_.Title -Path $ou `
-AccountPassword $tempPw -ChangePasswordAtLogon $true -Enabled $true
Add-ADGroupMember -Identity "All Staff" -Members $sam
if ($_.Department -eq "Finance") {
Add-ADGroupMember -Identity "Finance" -Members $sam
}
Write-Host "Created $sam" -ForegroundColor Green
}