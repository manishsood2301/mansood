$User = Get-LocalUser -Name "CorpLocalAdmin" -ErrorAction SilentlyContinue
if ($User -and $User.Enabled) {
    Write-Output "CorpLocalAdmin exists and is enabled."
    exit 0
} else {
    Write-Output "CorpLocalAdmin missing or disabled."
    exit 1
}
