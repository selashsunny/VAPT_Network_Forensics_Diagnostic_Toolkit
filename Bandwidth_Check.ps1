# Output file
$output = "$env:USERPROFILE\Desktop\bandwidth_report.txt"

Write-Host "Collecting network usage data..."
"===== BANDWIDTH USAGE REPORT =====" | Out-File $output

# Capture network statistics before
$start = Get-NetAdapterStatistics

Start-Sleep -Seconds 10

# Capture network statistics after
$end = Get-NetAdapterStatistics

# Calculate bandwidth usage
"===== ADAPTER USAGE (10 sec sample) =====" | Out-File $output -Append
foreach ($adapter in $start) {
    $endAdapter = $end | Where-Object {$_.Name -eq $adapter.Name}
    if ($endAdapter) {
        $rx = $endAdapter.ReceivedBytes - $adapter.ReceivedBytes
        $tx = $endAdapter.SentBytes - $adapter.SentBytes

        "Adapter: $($adapter.Name)" | Out-File $output -Append
        "Download (Bytes): $rx" | Out-File $output -Append
        "Upload (Bytes): $tx" | Out-File $output -Append
        "-----------------------------" | Out-File $output -Append
    }
}

# Top processes by network connections
"===== TOP PROCESSES BY CONNECTIONS =====" | Out-File $output -Append
Get-NetTCPConnection |
    Group-Object -Property OwningProcess |
    Sort-Object Count -Descending |
    Select-Object -First 15 |
    ForEach-Object {
        $proc = Get-Process -Id $_.Name -ErrorAction SilentlyContinue
        "$($proc.ProcessName) (PID: $($_.Name)) - Connections: $($_.Count)" | Out-File $output -Append
    }

# Active connections
"===== ACTIVE CONNECTIONS =====" | Out-File $output -Append
Get-NetTCPConnection | Select-Object LocalAddress,LocalPort,RemoteAddress,RemotePort,State,OwningProcess |
    Out-File $output -Append

# Top 10 processes by CPU (sometimes malware shows here)
"===== TOP CPU PROCESSES =====" | Out-File $output -Append
Get-Process | Sort-Object CPU -Descending | Select-Object -First 10 |
    Out-File $output -Append

Write-Host "Report saved to $output"