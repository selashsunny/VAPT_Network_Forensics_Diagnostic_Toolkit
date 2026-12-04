# ==============================
# WINDOWS VAPT AUTOMATION SCRIPT
# ==============================

$DELAY = 60
$LOG_FILE = "vapt_report.txt"

# Colors
function Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Good($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Bad($msg) { Write-Host "[CRITICAL] $msg" -ForegroundColor Red }

# Countdown Timer
function Countdown($seconds) {
    for ($i = $seconds; $i -gt 0; $i--) {
        Write-Host "`rNext command in $i sec..." -NoNewline
        Start-Sleep 1
    }
    Write-Host ""
}

# Safe command execution
function Run-Cmd($cmd) {
    Info "Running: $cmd"
    try {
        Invoke-Expression $cmd 2>&1 | Tee-Object -FilePath $LOG_FILE -Append
        Good "Completed"
    }
    catch {
        Bad "Failed: $cmd"
    }
    Countdown $DELAY
}

# ==============================
# MODE SELECTION
# ==============================

Write-Host ""
Write-Host "Select Scan Mode:" -ForegroundColor Cyan
Write-Host "1) Non-Admin Commands"
Write-Host "2) Admin Commands"
Write-Host "3) Full Scan"

$choice = Read-Host "Enter choice"

# ==============================
# COMMAND LISTS
# ==============================

$nonAdminCommands = @(
    "whoami",
    "hostname",
    "systeminfo",
    "ipconfig /all",
    "netstat -ano",
    "tasklist",
    "net user",
    "wmic qfe get HotFixID,InstalledOn",
    "dir C:\Users",
    "type C:\Windows\System32\drivers\etc\hosts"
)

$adminCommands = @(
    "net localgroup administrators",
    "net accounts",
    "secedit /export /cfg secpolicy.cfg",
    "schtasks /query /fo LIST /v",
    "wevtutil qe Security /c:10",
    "netsh advfirewall show allprofiles",
    "sc query",
    "wmic service list brief",
    "reg query HKLM\Software\Microsoft\Windows\CurrentVersion\Run",
    "reg query HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
)

# ==============================
# SELECT BASED ON MODE
# ==============================

if ($choice -eq "1") {
    $commands = $nonAdminCommands
    $mode = "Non-Admin"
}
elseif ($choice -eq "2") {
    $commands = $adminCommands
    $mode = "Admin Only"
}
elseif ($choice -eq "3") {
    $commands = $nonAdminCommands + $adminCommands
    $mode = "Full Scan"
}
else {
    Bad "Invalid choice"
    exit
}

# ==============================
# SHOW ESTIMATED TIME
# ==============================

$totalCommands = $commands.Count
$totalTime = $totalCommands * $DELAY

Write-Host ""
Info "Selected Mode: $mode"
Info "Total Commands: $totalCommands"
Info "Delay per Command: $DELAY sec"
Good "Estimated Total Time: $totalTime sec (~$($totalTime/60) minutes)"

Write-Host ""
Pause

# ==============================
# START SCAN
# ==============================

"===== VAPT Scan Started =====" | Out-File $LOG_FILE

foreach ($cmd in $commands) {
    Run-Cmd $cmd
}

# ==============================
# COMPLETION
# ==============================

Write-Host ""
Good "VAPT Scan Completed. Check $LOG_FILE"