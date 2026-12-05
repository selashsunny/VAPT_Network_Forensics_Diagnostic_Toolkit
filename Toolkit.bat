@echo off
setlocal EnableExtensions EnableDelayedExpansion
title VAPT Toolkit

REM ---- Where was the toolkit started from? Reports / ips.txt go here ----
set "WORKDIR=%CD%"
if /i "%CD%"=="%SystemRoot%\System32" set "WORKDIR=%USERPROFILE%"
if exist "%~dp0Bandwidth_Check.ps1" set "WORKDIR=%~dp0"
if exist "%~dp0Toolkit.sh" set "WORKDIR=%~dp0"
cd /d "%WORKDIR%"

set "RAW=https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main"
set "CACHE=%TEMP%\VAPT_Toolkit"

REM ---- ANSI colour support (Windows 10+) ----
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "R=%ESC%[0m"
set "B=%ESC%[1m"
set "DIM=%ESC%[90m"
set "C1=%ESC%[96m"
set "C2=%ESC%[36m"
set "C3=%ESC%[94m"
set "KEY=%ESC%[93m"
set "GRN=%ESC%[92m"
set "RED=%ESC%[91m"
set "YLW=%ESC%[33m"

REM ---- 1) Prefer Git Bash: delegates to the full Toolkit.sh menu ----
set "GITBASH="
if exist "%ProgramFiles%\Git\bin\bash.exe"       set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined GITBASH if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "GITBASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined GITBASH if exist "%LocalAppData%\Programs\Git\bin\bash.exe" set "GITBASH=%LocalAppData%\Programs\Git\bin\bash.exe"

if defined GITBASH (
    set "SHFILE=%~dp0Toolkit.sh"
    if not exist "!SHFILE!" call :GETSH
    if exist "!SHFILE!" (
        cls
        echo.
        echo   %B%%C1%=== V A P T   T O O L K I T ===%R%
        echo   %DIM%Starting the full menu via Git Bash...%R%
        set "TOOLKIT_WORKDIR=%WORKDIR%"
        "%GITBASH%" --login "!SHFILE!"
        goto :end
    )
)

REM ---- 2) No Git Bash: built-in menu. Missing files are fetched from GitHub on use ----
where python >nul 2>&1 && set "PY=python"
if not defined PY ( where py >nul 2>&1 && set "PY=py" )

:menu
cls
echo.
echo   %B%%C1%=== V A P T   T O O L K I T ===%R%
echo   %DIM%(basic mode - files not found here are fetched from GitHub when used)%R%
echo   %DIM%Tip: install Git for Windows to get the full cross-platform menu.%R%
echo   %DIM%Folder:%R% %WORKDIR%
echo.
echo   %B%%C2%-- ACTIVE SCANS ^& TOOLS --------------------------------%R%
echo    %KEY%[1]%R%  %B%Internal VAPT scan%R%          %DIM%PowerShell, admin recommended%R%
echo    %KEY%[2]%R%  %B%Bandwidth check%R%             %DIM%upload/download + top processes%R%
echo    %KEY%[3]%R%  %B%Botnet detection%R%            %DIM%heuristic compromise check%R%
echo    %KEY%[4]%R%  %B%ISP clean report%R%            %DIM%consolidated support diagnostic%R%
echo    %KEY%[5]%R%  %B%Quick network check%R%         %DIM%systeminfo, ipconfig, firewall%R%
echo    %KEY%[6]%R%  %B%Bulk IP info lookup%R%         %DIM%needs Python + ips.txt in this folder%R%
echo.
echo   %B%%C2%-- REFERENCE --------------------------------------------%R%
echo    %KEY%[7]%R%  %B%Server forensics cheat sheet%R%
echo    %KEY%[8]%R%  %B%Basic terminal commands%R%
echo    %KEY%[9]%R%  %B%DDoS triage playbook%R%
echo   %KEY%[10]%R%  %B%README%R%
echo.
echo    %KEY%[0]%R%  %B%Exit%R%
echo.
set "c="
set /p "c=  %C1%>%R% Choose [0-10]: "
echo.

if "%c%"=="1" (
    call :CONFIRM
    if "!ABORT!"=="0" call :RUNPS "Windows_Internal_Vapt_Automated_Script.ps1"
)
if "%c%"=="2" call :RUNPS "Bandwidth_Check.ps1"
if "%c%"=="3" call :RUNPS "Botnet_Detection.ps1"
if "%c%"=="4" call :RUNPS "Isp_Clean_Report.ps1"
if "%c%"=="5" call :RUNBAT "Network_Check.bat"
if "%c%"=="6" call :BULKIP
if "%c%"=="7" call :SHOW "Server Forencis Commands.txt"
if "%c%"=="8" call :SHOW "Basic Terminal Commands.txt"
if "%c%"=="9" call :SHOW "DDoS Activity Check From Customer Side.txt"
if "%c%"=="10" call :SHOW "README.md"
if "%c%"=="0" goto :end

echo.
echo   %DIM%Press any key to return to the menu...%R%
pause >nul
goto :menu

REM ===================== helpers =====================

:GET
REM  :GET "File Name.ext"  -> sets FILE (local copy if present, else downloaded to %CACHE%)
set "FILE="
set "G_NAME=%~1"
set "G_ALT=%G_NAME: =_%"
if exist "%~dp0%G_NAME%" set "FILE=%~dp0%G_NAME%"
if not defined FILE if exist "%~dp0%G_ALT%" set "FILE=%~dp0%G_ALT%"
if defined FILE exit /b 0
if not exist "%CACHE%" mkdir "%CACHE%"
set "FILE=%CACHE%\%G_ALT%"
if exist "%FILE%" del /q "%FILE%"
echo   %DIM%Fetching %G_NAME% from GitHub...%R%
powershell -NoProfile -Command "try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri ($env:RAW + '/' + [uri]::EscapeDataString($env:G_NAME)) -OutFile $env:FILE } catch { exit 1 }"
if errorlevel 1 set "FILE="
if defined FILE if not exist "%FILE%" set "FILE="
if not defined FILE echo   %RED%X Could not download %G_NAME% - offline, or not in the repo.%R%
exit /b 0

:GETSH
REM  download Toolkit.sh itself (when only Toolkit.bat was downloaded)
if not exist "%CACHE%" mkdir "%CACHE%"
set "SHFILE=%CACHE%\Toolkit.sh"
if exist "%SHFILE%" del /q "%SHFILE%"
set "G_NAME=Toolkit.sh"
set "FILE=%SHFILE%"
powershell -NoProfile -Command "try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri ($env:RAW + '/' + $env:G_NAME) -OutFile $env:FILE } catch { exit 1 }" >nul 2>&1
if errorlevel 1 set "SHFILE=%~dp0Toolkit.sh"
exit /b 0

:RUNPS
call :GET "%~1"
if not defined FILE exit /b 0
pushd "%WORKDIR%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%FILE%"
popd
exit /b 0

:RUNBAT
call :GET "%~1"
if not defined FILE exit /b 0
pushd "%WORKDIR%"
call "%FILE%"
popd
exit /b 0

:SHOW
call :GET "%~1"
if not defined FILE exit /b 0
type "%FILE%" | more
exit /b 0

:CONFIRM
setlocal enabledelayedexpansion
echo.
echo   %B%%YLW%+-----------------------------------------------------+%R%
echo   %B%%YLW%^|%R%  AUTHORIZATION CHECK%R%
echo   %B%%YLW%+-----------------------------------------------------+%R%
echo   %YLW%This runs privileged recon / scanning commands.%R%
echo   %YLW%Only use it on systems or networks you own, or are%R%
echo   %YLW%explicitly authorized to test or audit.%R%
echo.
set /p "CONFIRMED=  Type YES to confirm you are authorized: "
endlocal & set "CONFIRMED=%CONFIRMED%"
if /i not "%CONFIRMED%"=="YES" (
    echo   %RED%X Aborted.%R%
    set "ABORT=1"
) else (
    set "ABORT=0"
)
exit /b 0

:BULKIP
if not defined PY (
    echo   %RED%X Python was not found on PATH. Install Python 3 from python.org.%R%
    exit /b 0
)
if not exist "%WORKDIR%\ips.txt" (
    echo   %YLW%! ips.txt not found - creating an empty one.%R%
    echo   Add IPs, one per line, save, then run this option again.
    type nul > "%WORKDIR%\ips.txt"
    notepad "%WORKDIR%\ips.txt"
    exit /b 0
)
call :GET "Bulk IP Address Info Lookup.py"
if not defined FILE exit /b 0
pushd "%WORKDIR%"
%PY% "%FILE%"
popd
echo   %GRN%Lookup finished - see ip_results.csv in %WORKDIR%%R%
exit /b 0

:end
echo.
echo   %GRN%Thanks for using the VAPT Toolkit - stay authorized, stay safe!%R%
endlocal
