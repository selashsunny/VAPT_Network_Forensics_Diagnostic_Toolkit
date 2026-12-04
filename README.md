# Internal VAPT & Network Diagnostic Toolkit

**Repo:** [selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit](https://github.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit)

A set of scripts used for internal network/VAPT (Vulnerability Assessment & Penetration Testing) checks, diagnostics, and recon on systems you are authorized to test.

> ⚠️ **Authorized use only.** These scripts run privileged/intrusive commands (firewall, SSH config, SQL injection tests, port scanning, etc.). Only run them against systems and networks you own or have explicit written permission to test.

---

## Contents

| File | Platform | Purpose |
|---|---|---|
| `Windows_Internal_Vapt_Automated_Script.ps1` | Windows (PowerShell) | Interactive VAPT recon — system info, network config, user/admin enumeration, firewall, scheduled tasks, registry autoruns |
| `Linux_Internal_Vapt_Automated_Script.sh` | Linux (Bash) | Interactive VAPT recon — user enum, listening ports, web root checks, SSH config, firewall rules, rootkit scans |
| `Web_Pentest_Automation.py`¹ | Linux (Bash) | Automated web app scan chaining Nmap → WhatWeb → Nikto → OWASP ZAP baseline → SQLMap |
| `Network_Check.bat` | Windows (CMD) | Quick non-interactive network/system diagnostic dump to a text report |
| `Bulk_IP_Address_Info_Lookup.py` | Cross-platform (Python) | Looks up geolocation/ASN info for a list of IPs via ipinfo.io, exports to CSV |
| `Basic_Terminal_Commands.txt` | Reference | Cheat sheet of common Linux/pentest terminal commands |

¹ Despite the `.py` extension, this file's contents are a **Bash script**. Rename it to `web_pentest_automation.sh` in your repo, or see the note below.

---

## Requirements

- **Windows scripts:** PowerShell 5+ (run as Administrator for the Admin/Full scan modes), CMD for `Network_Check.bat`.
- **Linux scripts:** Bash, plus for the full VAPT script: `ss`, `lsof`, `curl`, `openssl`, `docker` (optional), and for the web pentest script: `nmap`, `whatweb`, `nikto`, `sqlmap`, `docker` (for the ZAP baseline scan) — install via `sudo apt install nmap whatweb nikto sqlmap docker.io`.
- **Python script:** Python 3 + `requests` (`pip install requests`).

---

## Usage

### 1. Windows Internal VAPT (`Windows_Internal_Vapt_Automated_Script.ps1`)
```powershell
powershell -ExecutionPolicy Bypass -File Windows_Internal_Vapt_Automated_Script.ps1
```
Choose mode 1 (non-admin), 2 (admin-only, run shell as Administrator), or 3 (full). Output logs to `vapt_report.txt` in the working directory, with a configurable delay between commands (default 60s).

### 2. Linux Internal VAPT (`Linux_Internal_Vapt_Automated_Script.sh`)
```bash
chmod +x Linux_Internal_Vapt_Automated_Script.sh
./Linux_Internal_Vapt_Automated_Script.sh
```
Choose mode 1 (non-sudo), 2 (sudo-only), or 3 (full). Before running, edit the hardcoded `ip`/`yourdomain.com` placeholders inside the script's `curl`/`openssl` lines to your actual target. Output logs to `vapt_report.txt`.

### 3. Web Pentest Automation (`Web_Pentest_Automation.py` → run as Bash)
```bash
chmod +x web_pentest_automation.sh
./web_pentest_automation.sh https://target.example.com
```
Requires `nmap`, `whatweb`, `nikto`, `sqlmap`, `docker` installed and on `PATH`. Produces a timestamped `pentest_report_<epoch>/` folder containing `nmap.txt`, `whatweb.txt`, `nikto.txt`, `zap_report.html`, and a `sqlmap/` results folder, then auto-opens the ZAP report.

### 4. Network Check (`Network_Check.bat`)
```cmd
Network_Check.bat
```
No prompts — runs straight through and writes `network_report.txt` to your Desktop (system info, ipconfig, netstat, tasklist, Wi-Fi profiles, firewall status, open ports).

### 5. Bulk IP Info Lookup (`Bulk_IP_Address_Info_Lookup.py`)
```bash
pip install requests
# create ips.txt with one IP per line in the same folder
python Bulk_IP_Address_Info_Lookup.py
```
Reads `ips.txt`, queries ipinfo.io for each IP, and writes results to `ip_results.csv`.

### 6. Basic Terminal Commands (`Basic_Terminal_Commands.txt`)
Reference cheat sheet — open and read, nothing to execute.

---

## Running directly from GitHub (no clone/download)

Repo: **https://github.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit**

Each script's **raw** URL can be piped straight into an interpreter — no `git clone` needed. (These use the `main` branch; swap to `master` in the URL if that's what your repo uses.)

**Linux / macOS (bash scripts):**
```bash
# Internal VAPT
bash <(curl -fsSL https://raw.githubusercontent.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit/main/Linux_Internal_Vapt_Automated_Script.sh)

# Web Pentest Automation (needs a target argument)
bash <(curl -fsSL https://raw.githubusercontent.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit/main/Web_Pentest_Automation.py) https://target.example.com
```

**Windows PowerShell:**
```powershell
iex (irm https://raw.githubusercontent.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit/main/Windows_Internal_Vapt_Automated_Script.ps1)
```

**Windows CMD (batch files can't be piped — download-and-run in one line instead):**
```cmd
curl -o Network_Check.bat https://raw.githubusercontent.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit/main/Network_Check.bat && Network_Check.bat
```

**Python script (download-and-run, since `python` can't execute from stdin cleanly cross-platform):**
```bash
curl -o bulk_ip_info.py https://raw.githubusercontent.com/selashsunny/Internal_VAPT_Network_Diagnostic_Toolkit/main/Bulk_IP_Address_Info_Lookup.py && python3 bulk_ip_info.py
```

> ⚠️ Piping `curl | bash` / `irm | iex` runs code straight from the internet with your current privileges. Only do this with your own repo/URL that you control and trust, and double-check the raw URL before running — especially for the `irm | iex` PowerShell pattern, which is a common technique abused by malware droppers, so some security tooling and auditors will flag it even when it's your own legitimate script.

---

## Notes

- All interactive scripts (`Windows_...ps1`, `Linux_...sh`) use a per-command delay as a simple rate-limit/output-pacing mechanism — adjust `$DELAY` / `DELAY` at the top of each script to suit your environment.
- Scripts that write a `vapt_report.txt` or `network_report.txt` will overwrite/append to any existing file of that name in the working directory — run each scan from a dedicated folder per target/engagement.
- Rename `Web_Pentest_Automation.py` to a `.sh` extension in the repo so its real (Bash) nature is clear to anyone cloning it.
