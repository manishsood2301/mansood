try {
    $Service = Get-Service -Name "wuauserv" -ErrorAction Stop
    if ($Service.Status -eq "Running") {
        Write-Output "Healthy: Windows Update service is running."
        exit 0
    }
    else {
        Write-Warning "Non-Compliant: Windows Update service is $($Service.Status)."
        exit 1
    }
}
catch {
    Write-Error "Detection failed: $_"
    exit 1
}
