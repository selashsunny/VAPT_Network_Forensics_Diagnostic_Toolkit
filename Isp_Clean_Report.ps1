# Output file
$output = "$env:USERPROFILE\Desktop\ISP_Network_Report.txt"

# Helper function for section headers
function Write-Section {
    param ($title)
    "`n==================== $title ====================`n" | Out-File $output -Append
}

# Start report
"ISP NETWORK ANALYSIS REPORT" | Out-File $output
"Generated on: $(Get-Date)" | Out-File $output -Append

# System Info
Write-Section "SYSTEM INFO"
Get-ComputerInfo | Select-Object CsName, WindowsVersion, OsArchitecture | Out-File $output -Append

# IP Configuration
Write-Section "IP CONFIGURATION"
ipconfig /all | Out-File $output -Append

# Network Usage Sample (10 sec)
Write-Section "BANDWIDTH USAGE (10 sec sample)"
$start = Get-NetAdapterStatistics
Start-Sleep -Seconds 10
$end = Get-NetAdapterStatistics

foreach ($adapter in $start) {
    $endAdapter = $end | Where-Object {$_.Name -eq $adapter.Name}
    if ($endAdapter) {
        $rx = $endAdapter.ReceivedBytes - $adapter.ReceivedBytes
        $tx = $endAdapter.SentBytes - $adapter.SentBytes

        "Adapter: $($adapter.Name)" | Out-File $output -Append
        "Download (MB): {0:N2}" -f ($rx / 1MB) | Out-File $output -Append
        "Upload   (MB): {0:N2}" -f ($tx / 1MB) | Out-File $output -Append

        if ($tx -gt $rx) {
            "⚠️ High Upload Detected" | Out-File $output -Append
        }

        "----------------------------------------" | Out-File $output -Append
    }
}

# Top Processes by Connections
Write-Section "TOP PROCESSES BY CONNECTION COUNT"
$topProcesses = Get-NetTCPConnection |
    Group-Object OwningProcess |
    Sort-Object Count -Descending |
    Select-Object -First 15

foreach ($proc in $topProcesses) {
    $p = Get-Process -Id $proc.Name -ErrorAction SilentlyContinue
    $name = if ($p) { $p.ProcessName } else { "Unknown" }

    "$name (PID: $($proc.Name)) - Connections: $($proc.Count)" | Out-File $output -Append

    if ($proc.Count -gt 100) {
        "⚠️ Suspicious: High number of connections" | Out-File $output -Append
    }
}

# Active External Connections (Filtered)
Write-Section "ACTIVE EXTERNAL CONNECTIONS"
Get-NetTCPConnection |
    Where-Object {$_.RemoteAddress -notlike "127.*" -and $_.State -eq "Established"} |
    Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State, OwningProcess |
    Out-File $output -Append

# Top CPU Processes
Write-Section "TOP CPU USAGE PROCESSES"
Get-Process |
    Sort-Object CPU -Descending |
    Select-Object -First 10 Name, Id, CPU |
    Out-File $output -Append

# Listening Ports
Write-Section "LISTENING PORTS"
Get-NetTCPConnection -State Listen |
    Select-Object LocalAddress, LocalPort, OwningProcess |
    Out-File $output -Append

# Firewall Status
Write-Section "FIREWALL STATUS"
netsh advfirewall show allprofiles | Out-File $output -Append

# End
Write-Section "END OF REPORT"

Write-Host "✅ Clean ISP report generated at: $output"