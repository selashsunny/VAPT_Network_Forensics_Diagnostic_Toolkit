$output = "$env:USERPROFILE\Desktop\Botnet_Analysis_Report.txt"

function Write-Section {
    param ($title)
    "`n==================== $title ====================`n" | Out-File $output -Append
}

# Start report
"BOTNET DETECTION REPORT" | Out-File $output
"Generated on: $(Get-Date)" | Out-File $output -Append

# --- Bandwidth Check ---
Write-Section "BANDWIDTH ANALYSIS (10 sec sample)"
$start = Get-NetAdapterStatistics
Start-Sleep -Seconds 10
$end = Get-NetAdapterStatistics

$highUploadFlag = $false

foreach ($adapter in $start) {
    $endAdapter = $end | Where-Object {$_.Name -eq $adapter.Name}
    if ($endAdapter) {
        $rx = $endAdapter.ReceivedBytes - $adapter.ReceivedBytes
        $tx = $endAdapter.SentBytes - $adapter.SentBytes

        "Adapter: $($adapter.Name)" | Out-File $output -Append
        "Download (MB): {0:N2}" -f ($rx / 1MB) | Out-File $output -Append
        "Upload   (MB): {0:N2}" -f ($tx / 1MB) | Out-File $output -Append

        if ($tx -gt ($rx * 1.5) -and $tx -gt 5MB) {
            "⚠️ ALERT: Unusual High Upload Activity" | Out-File $output -Append
            $highUploadFlag = $true
        }

        "----------------------------------------" | Out-File $output -Append
    }
}

# --- Connection Analysis ---
Write-Section "CONNECTION ANALYSIS"
$connections = Get-NetTCPConnection -State Established

$totalConnections = $connections.Count
"Total Established Connections: $totalConnections" | Out-File $output -Append

if ($totalConnections -gt 200) {
    "⚠️ ALERT: Excessive number of connections" | Out-File $output -Append
}

# Group by process
Write-Section "TOP PROCESSES BY CONNECTION COUNT"
$procGroups = $connections | Group-Object OwningProcess | Sort-Object Count -Descending

$procGroups | Select-Object -First 10 | ForEach-Object {
    $proc = Get-Process -Id $_.Name -ErrorAction SilentlyContinue
    $name = if ($proc) { $proc.ProcessName } else { "Unknown" }

    "$name (PID: $($_.Name)) - Connections: $($_.Count)" | Out-File $output -Append

    if ($_.Count -gt 100) {
        "⚠️ ALERT: Process with unusually high connections" | Out-File $output -Append
    }
}

# --- Target IP Analysis ---
Write-Section "TOP REMOTE IP TARGETS"
$ipGroups = $connections | Group-Object RemoteAddress | Sort-Object Count -Descending

$ipGroups | Select-Object -First 10 | ForEach-Object {
    "$($_.Name) - Connections: $($_.Count)" | Out-File $output -Append

    if ($_.Count -gt 50) {
        "⚠️ ALERT: Repeated connections to same IP (possible flood target)" | Out-File $output -Append
    }
}

# --- Port Scan / Random Target Detection ---
Write-Section "PORT / TARGET DISTRIBUTION CHECK"
$uniqueIPs = $ipGroups.Count

"Unique Remote IPs: $uniqueIPs" | Out-File $output -Append

if ($uniqueIPs -gt 150) {
    "⚠️ ALERT: Too many unique destinations (possible scanning/botnet spread)" | Out-File $output -Append
}

# --- Final Verdict ---
Write-Section "FINAL ANALYSIS"

if ($highUploadFlag -or $totalConnections -gt 200 -or $uniqueIPs -gt 150) {
    "⚠️ RESULT: POTENTIAL BOTNET / MALICIOUS ACTIVITY DETECTED" | Out-File $output -Append
} else {
    "✅ RESULT: No strong botnet indicators detected" | Out-File $output -Append
}

Write-Section "END OF REPORT"

Write-Host "✅ Botnet analysis report generated at: $output"