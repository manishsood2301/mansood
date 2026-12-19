try {
    Set-Service -Name "wuauserv" -StartupType Automatic -ErrorAction Stop
    Start-Service -Name "wuauserv" -ErrorAction Stop
    Write-Output "Remediated: Windows Update service started and set to Automatic."
    exit 0
}
catch {
    Write-Error "Remediation failed: $_"
    exit 1
}
