# VAPT & Network Forensics Diagnostic Toolkit

A collection of scripts and command references used for **internal network diagnostics, ISP-side troubleshooting, botnet/DDoS triage, and authorized VAPT (Vulnerability Assessment & Penetration Testing)** work.

> ⚠️ **Authorized Use Only**
> These scripts run privileged system/network commands (process inspection, firewall rules, registry, SSH keys, active web-app scanning, etc.). Use them **only** on systems and networks you own or are explicitly authorized to test/audit (e.g. your own ISP infrastructure, a client engagement with signed scope, or your own lab). Running scanning/exploitation tools (`nmap`, `nikto`, `sqlmap`, ZAP, `hydra`, `hashcat`, etc.) against systems you don't own or lack written authorization for may be illegal in your jurisdiction. You are responsible for how you use these.

---

## 🚀 Quick Start — Run The Menu Without Cloning

The unified launchers can be started straight from GitHub. **Nothing else needs to be downloaded first** — when you pick a menu option, the launcher fetches that one script from this repo and runs it.

**Linux / macOS / WSL / Git Bash** — `Toolkit.sh`:
```bash
bash <(curl -fsSL https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Toolkit.sh)
```
> Use `bash <(curl ...)` exactly as shown. `curl ... | bash` will not work because the menu needs your keyboard input.

**Windows** — `Toolkit.bat`, from CMD:
```cmd
powershell -NoProfile -Command "iwr -UseBasicParsing https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Toolkit.bat -OutFile $env:TEMP\VAPT_Toolkit.bat" && "%TEMP%\VAPT_Toolkit.bat"
```

**Windows** — `Toolkit.bat`, from PowerShell:
```powershell
iwr -UseBasicParsing https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Toolkit.bat -OutFile $env:TEMP\VAPT_Toolkit.bat; & "$env:TEMP\VAPT_Toolkit.bat"
```

Or just download the file and double-click it:
- `Toolkit.sh` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Toolkit.sh
- `Toolkit.bat` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Toolkit.bat

*Read any script before running it from the internet — that applies to this repo too.*

### Already cloned?

```bash
chmod +x Toolkit.sh
./Toolkit.sh          # Linux / macOS / WSL / Git Bash
```
```cmd
Toolkit.bat           :: Windows (or just double-click it)
```
Local copies are always used first; GitHub is only contacted for files that are missing.

---

## ✨ Launcher Features

| Launcher | What it does |
|---|---|
| `Toolkit.sh` | The full menu. Detects Linux / macOS / Windows (WSL, Git Bash, MSYS2), shows a status panel (OS, Python, scripts found locally), and keeps every option visible in the same colors — tools that don't apply to your platform tell you so when selected instead of being hidden |
| `Toolkit.bat` | Windows launcher. With Git Bash installed it hands off to `Toolkit.sh` (and downloads `Toolkit.sh` itself if it isn't next to it). Without Git Bash it falls back to a native "basic mode" menu covering the PowerShell / CMD / Python tools — no bash required |

What's new:

- **Run directly from GitHub** — missing scripts are downloaded on demand from the `main` branch into a temp folder, so you always run the latest version. No clone needed.
- **Local-first** — if a script sits next to the launcher it is used as-is (no network needed).
- **Reports land where you started** — output files and `ips.txt` use the folder you launched from, not the temp download folder.
- **Authorization check** — scanning/recon tools require typing `YES` first.
- **Consistent menu colors** and a single-box status panel; `NO_COLOR=1` disables color and `TOOLKIT_ASCII=1` gives plain-ASCII boxes for old terminals.
- **Windows-friendly `Toolkit.bat`** — ASCII-only with CRLF line endings, so it no longer prints garbage errors in `cmd.exe`.
- **Line-ending self-repair** — if `Toolkit.sh` was saved with Windows (CRLF) line endings, it fixes itself and restarts. Downloaded `.sh` / `.py` / `.txt` files are cleaned the same way.
- **Environment check** (menu option 13 in `Toolkit.sh`) — shows Python / PowerShell / CMD availability and which scripts are local vs fetched online.
- **Web pentest runs correctly** — `Web Pentest Automation.py` is a Bash script despite its extension, and the launcher runs it with `bash`.
- Works with the repo's real filenames, including the ones that contain spaces.

Advanced environment variables (`Toolkit.sh`): `TOOLKIT_RAW` (use a different raw-file base URL, e.g. a fork or a pinned commit), `TOOLKIT_WORKDIR` (where reports are written), `NO_COLOR`, `TOOLKIT_COLOR`, `TOOLKIT_ASCII`.

> **Pin a version:** the launchers pull from `main`. To freeze a known-good version, replace `main` in the URLs with a tag or commit hash (and set `TOOLKIT_RAW` the same way).

---

## 📁 Toolkit Contents

| # | File | Platform | Purpose |
|---|------|----------|---------|
| 0 | `Toolkit.sh` / `Toolkit.bat` | Linux / macOS / Windows | Unified menu-driven launcher — detects your OS and runs (or downloads, then runs) the matching script from this repo |
| 1 | `Windows_Internal_Vapt_Automated_Script.ps1` | Windows (PowerShell) | Menu-driven internal VAPT recon — runs non-admin / admin / full command sets (systeminfo, netstat, tasklist, local admins, scheduled tasks, Run-key persistence, event logs) with a delay between each command, logs everything to `vapt_report.txt` |
| 2 | `Linux_Internal_Vapt_Automated_Script.sh` | Linux (Bash) | Same concept for Linux — non-sudo / sudo / full modes covering users, SSH config, web root checks, nginx/apache/mysql configs, cron, Docker, rootkit scans (rkhunter/chkrootkit), logs to `vapt_report.txt` |
| 3 | `Web Pentest Automation.py` *(actually a Bash script)* | Linux (Bash) | Automated web-app pentest pipeline: dependency check → Nmap → WhatWeb → Nikto → OWASP ZAP baseline (Docker) → SQLMap, with a timestamped report folder |
| 4 | `Bandwidth_Check.ps1` | Windows (PowerShell) | 10-second adapter bandwidth sample (upload/download) + top processes by connection count + top CPU processes → `bandwidth_report.txt` on Desktop |
| 5 | `Botnet_Detection.ps1` | Windows (PowerShell) | Heuristic botnet/compromise check — flags high upload vs download, excessive established connections, processes with abnormal connection counts, and too many unique remote IPs → `Botnet_Analysis_Report.txt` |
| 6 | `Isp_Clean_Report.ps1` | Windows (PowerShell) | Consolidated "clean" diagnostic report for ISP support use — system info, IP config, bandwidth sample, top connections/processes, listening ports, firewall status → `ISP_Network_Report.txt` |
| 7 | `Network_Check.bat` | Windows (CMD) | Lightweight all-in-one report (systeminfo, ipconfig, netstat, tasklist, NIC info, Wi-Fi profiles, firewall, open ports) → `network_report.txt` on Desktop |
| 8 | `Bulk IP Address Info Lookup.py` | Python 3 | Reads IPs from `ips.txt`, queries ipinfo.io for geo/org/hostname info for each, writes results to `ip_results.csv` |
| 9 | `Basic Terminal Commands.txt` | Reference | Cheat sheet of Linux/Kali terminal, networking, Wi-Fi, enumeration, and pentest-tool commands |
| 10 | `Server Forencis Commands.txt` | Reference | Linux server forensics cheat sheet — binary verification, process inspection, persistence checks (cron/systemd), suspicious file hunting, SSH key/log review |
| 11 | `DDoS Activity Check From Customer Side.txt` | Reference | ISP support playbook for triaging a customer suspected of DDoS/botnet activity — CPE health, connected devices, traffic pattern, malware, Wi-Fi security, PPPoE misuse, port forwarding, quick-fix checklist |

### `Toolkit.sh` menu

| Option | Tool | Runs on |
|---|---|---|
| 1 | Internal VAPT scan (Linux) | Linux / macOS |
| 2 | Web app pentest pipeline | Linux / macOS |
| 3 | Internal VAPT scan (Windows) | Windows / anywhere `powershell.exe` exists |
| 4 | Bandwidth check | Windows |
| 5 | Botnet detection | Windows |
| 6 | ISP clean report | Windows |
| 7 | Quick network check | Windows (`cmd.exe`) |
| 8 | Bulk IP info lookup | Any OS with Python 3 |
| 9–11 | Reference cheat sheets | Any |
| 12 | README | Any |
| 13 | Environment check | Any |

`Toolkit.bat` basic mode offers options 1–10 (Windows scan, bandwidth, botnet, ISP report, network check, bulk IP lookup, three cheat sheets, README).

---

## 🧰 Requirements

| Tool/Script type | Requirements |
|---|---|
| `Toolkit.sh` | `bash`, plus `curl` or `wget` (or `powershell.exe` on Windows) to fetch missing scripts. |
| `Toolkit.bat` | Windows 10+ CMD and PowerShell (for downloads). Git for Windows is optional but gives the full menu. |
| `.ps1` (PowerShell) | Windows 10/11 or Windows Server, PowerShell 5.1+ (or PowerShell 7+). Run as **Administrator** for the admin/full modes. |
| `.sh` (Bash) | Linux with `bash`. `Web Pentest Automation.py` additionally needs `nmap`, `whatweb`, `nikto`, `sqlmap`, and `docker` installed and on `PATH`. |
| `.bat` | Windows CMD — no extra setup. |
| `.py` | Python 3.x + `pip install requests` for the bulk IP lookup script. |

PowerShell scripts may need execution policy relaxed for the session (the launchers already do this for you):
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

---

## ▶️ Usage (after cloning)

```bash
git clone https://github.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit.git
cd VAPT_Network_Forensics_Diagnostic_Toolkit
```

- **Unified launcher (recommended):** `./Toolkit.sh` or double-click `Toolkit.bat`.
- **PowerShell scripts:** right-click → *Run with PowerShell* (as Administrator), or:
  ```powershell
  .\Windows_Internal_Vapt_Automated_Script.ps1
  ```
- **Bash scripts:**
  ```bash
  chmod +x Linux_Internal_Vapt_Automated_Script.sh
  ./Linux_Internal_Vapt_Automated_Script.sh
  ```
  For the web pentest script (despite the `.py` name it's a Bash script — run it with `bash`):
  ```bash
  bash "Web Pentest Automation.py" https://target-you-are-authorized-to-test.com
  ```
- **Batch file:** `Network_Check.bat`
- **Bulk IP lookup:** put IPs (one per line) into `ips.txt` next to the script, then:
  ```bash
  pip install requests
  python "Bulk IP Address Info Lookup.py"
  ```

---

## 🔗 Direct "Run Without Cloning" Links (individual scripts)

Prefer running a single script instead of the menu? Fetch and run it in one line. **Read any script before piping it into a shell/interpreter.**

> Replace `main` below with your repo's actual default branch name if it isn't `main`. Spaces in filenames are written as `%20` in URLs.

### Windows PowerShell — run directly in memory
```powershell
irm https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Windows_Internal_Vapt_Automated_Script.ps1 | iex
```
```powershell
irm https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Bandwidth_Check.ps1 | iex
```
```powershell
irm https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Botnet_Detection.ps1 | iex
```
```powershell
irm https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Isp_Clean_Report.ps1 | iex
```
*(Run PowerShell as Administrator for scripts with an admin/full mode.)*

### Linux Bash — run directly via curl
```bash
bash <(curl -fsSL https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Linux_Internal_Vapt_Automated_Script.sh)
```
```bash
bash <(curl -fsSL "https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Web%20Pentest%20Automation.py") https://target-you-are-authorized-to-test.com
```

### Python — run directly via curl
```bash
curl -fsSL "https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Bulk%20IP%20Address%20Info%20Lookup.py" | python3
```
*(Make sure `ips.txt` exists in your current working directory first, since the script reads it from there.)*

### Windows CMD (`.bat`)
CMD can't pipe a remote file straight into execution, so download-then-run in one line:
```cmd
powershell -c "iwr https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Network_Check.bat -OutFile network_check.bat" && network_check.bat
```

### Reference / cheat-sheet files (view, don't execute)
- `Basic Terminal Commands.txt` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Basic%20Terminal%20Commands.txt
- `Server Forencis Commands.txt` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Server%20Forencis%20Commands.txt
- `DDoS Activity Check From Customer Side.txt` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/DDoS%20Activity%20Check%20From%20Customer%20Side.txt

---

## 📤 Output Locations

| Script | Output |
|---|---|
| Windows VAPT script | `vapt_report.txt` (folder you launched from) |
| Linux VAPT script | `vapt_report.txt` (folder you launched from) |
| Web pentest script | `pentest_report_<timestamp>/` folder (nmap.txt, whatweb.txt, nikto.txt, zap_report.html, sqlmap/) |
| Bandwidth check | `Desktop\bandwidth_report.txt` |
| Botnet detection | `Desktop\Botnet_Analysis_Report.txt` |
| ISP clean report | `Desktop\ISP_Network_Report.txt` |
| Network check (.bat) | `Desktop\network_report.txt` |
| Bulk IP lookup | `ip_results.csv` (folder you launched from) |
| Unified launcher (`Toolkit.sh` / `Toolkit.bat`) | Whatever the script it ran outputs (see rows above). Downloaded scripts are cached in a temp folder (`%TEMP%\VAPT_Toolkit` on Windows, `/tmp/vapt_toolkit` elsewhere); reports are not written there |

---

## 🛠️ Troubleshooting

- **`Toolkit.bat` prints strange errors like `'werShell' is not recognized`** — the file has Unix line endings or non-ASCII characters. Re-download it unmodified (the repo's `.gitattributes` should keep `*.bat` as CRLF).
- **`Toolkit.sh` shows a syntax error near `;;`** — Windows line endings. Run `bash Toolkit.sh` once (it repairs itself) or `sed -i 's/\r$//' Toolkit.sh`.
- **"Could not download …"** — you are offline, or the file name/branch in the repo changed. Check the URL in a browser.
- **Menu looks plain in old terminals** — run with `TOOLKIT_ASCII=1` (and `NO_COLOR=1`).

Recommended `.gitattributes` for contributors:
```
*.sh  text eol=lf
*.bat text eol=crlf
```

---

## 📝 Notes

- All automation scripts intentionally pace command execution (configurable `$DELAY` / `DELAY` variable) so output is readable and to avoid overwhelming a live/production host during an engagement — adjust as needed.
- Reports may contain sensitive data (configs, `.env` contents, SSH keys, hashes, customer IPs) — store and share report files securely, and purge them when an engagement/audit is closed.
- Contributions/PRs welcome — please keep new scripts scoped to **authorized defensive diagnostics or sanctioned VAPT use**.

## 📄 License

Released under the MIT License. Use at your own risk.

---
<div align="center">⭐ If this helped you, please star the repo and share it!</div>

---
### ☕ Support
<a href="https://www.buymeacoffee.com/selashsunny" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>
