[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$InputFile,

    [int]$StaleDays = 90,

    [string]$ExportCsvPath = ".\StaleDevices_Report.csv"
)

try {
    Write-Host "Reading device inventory from $InputFile..." -ForegroundColor Cyan
    $Devices = Get-Content -Path $InputFile -Raw -ErrorAction Stop | ConvertFrom-Json
    $ActionLog = @()

    foreach ($device in $Devices) {
        if ($device.daysSinceLastSync -ge $StaleDays) {
            # SupportsShouldProcess enables -WhatIf and -Confirm automatically!
            if ($PSCmdlet.ShouldProcess($device.deviceName, "Retire stale device ($($device.daysSinceLastSync) days inactive)")) {
                $Status = "Retired"
            }
            else {
                $Status = "WhatIf-Simulated"
            }

            $ActionLog += [PSCustomObject]@{
                DeviceName   = $device.deviceName
                Owner        = if ($device.userPrincipalName) { $device.userPrincipalName } else { "Unassigned" }
                DaysInactive = $device.daysSinceLastSync
                ActionStatus = $Status
                Timestamp    = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
            }
        }
    }

    # Export clean report for Power BI / audit logs
    if ($ActionLog.Count -gt 0) {
        $ActionLog | Export-Csv -Path $ExportCsvPath -NoTypeInformation
        Write-Host "Audit report saved to $ExportCsvPath" -ForegroundColor Green
        $ActionLog | Format-Table -AutoSize
    }
    else {
        Write-Host "No stale devices found above $StaleDays days." -ForegroundColor Yellow
    }
}
catch {
    Write-Error "Script execution failed: $_"
}
