@echo off
echo ==========================================
echo   NETWORK DIAGNOSTIC REPORT
echo ==========================================
echo.

set OUTPUT=%USERPROFILE%\Desktop\network_report.txt

echo Creating report at %OUTPUT%
echo Please wait...
echo.

echo ===== SYSTEM INFO ===== > %OUTPUT%
systeminfo >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== IP CONFIG ===== >> %OUTPUT%
ipconfig /all >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== ACTIVE NETWORK CONNECTIONS ===== >> %OUTPUT%
netstat -ano >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== RUNNING PROCESSES ===== >> %OUTPUT%
tasklist >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== NETWORK INTERFACES ===== >> %OUTPUT%
wmic nic get name,macaddress,speed >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== WIFI PROFILES ===== >> %OUTPUT%
netsh wlan show profiles >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== RECENT NETWORK STATS ===== >> %OUTPUT%
netstat -e >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== FIREWALL STATUS ===== >> %OUTPUT%
netsh advfirewall show allprofiles >> %OUTPUT%

echo. >> %OUTPUT%
echo ===== OPEN PORTS ===== >> %OUTPUT%
netstat -ab >> %OUTPUT%

echo.
echo ==========================================
echo Report generated successfully!
echo File: %OUTPUT%
echo ==========================================
pause