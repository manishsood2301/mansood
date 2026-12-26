$AdminUser = "CorpLocalAdmin"
$User = Get-LocalUser -Name $AdminUser -ErrorAction SilentlyContinue
if (-not $User) {
    New-LocalUser -Name $AdminUser -NoPassword -AccountNeverExpires -Description "Intune LAPS Managed Admin"
} elseif (-not $User.Enabled) {
    Enable-LocalUser -Name $AdminUser
}
Add-LocalGroupMember -Group "Administrators" -Member $AdminUser -ErrorAction SilentlyContinue
