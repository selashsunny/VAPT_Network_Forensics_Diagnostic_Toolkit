# VAPT & Network Forensics Diagnostic Toolkit

A collection of scripts and command references used for **internal network diagnostics, ISP-side troubleshooting, botnet/DDoS triage, and authorized VAPT (Vulnerability Assessment & Penetration Testing)** work.

> ⚠️ **Authorized Use Only**
> These scripts run privileged system/network commands (process inspection, firewall rules, registry, SSH keys, active web-app scanning, etc.). Use them **only** on systems and networks you own or are explicitly authorized to test/audit (e.g. your own ISP infrastructure, a client engagement with signed scope, or your own lab). Running scanning/exploitation tools (`nmap`, `nikto`, `sqlmap`, ZAP, `hydra`, `hashcat`, etc.) against systems you don't own or lack written authorization for may be illegal in your jurisdiction. You are responsible for how you use these.

---

## 📁 Toolkit Contents

| # | File | Platform | Purpose |
|---|------|----------|---------|
| 1 | `Windows_Internal_Vapt_Automated_Script.ps1` | Windows (PowerShell) | Menu-driven internal VAPT recon — runs non-admin / admin / full command sets (systeminfo, netstat, tasklist, local admins, scheduled tasks, Run-key persistence, event logs) with a delay between each command, logs everything to `vapt_report.txt` |
| 2 | `Linux_Internal_Vapt_Automated_Script.sh` | Linux (Bash) | Same concept for Linux — non-sudo / sudo / full modes covering users, SSH config, web root checks, nginx/apache/mysql configs, cron, Docker, rootkit scans (rkhunter/chkrootkit), logs to `vapt_report.txt` |
| 3 | `Web_Pentest_Automation.py` *(actually a Bash script)* | Linux (Bash) | Automated web-app pentest pipeline: dependency check → Nmap → WhatWeb → Nikto → OWASP ZAP baseline (Docker) → SQLMap, with a timestamped report folder |
| 4 | `Bandwidth_Check.ps1` | Windows (PowerShell) | 10-second adapter bandwidth sample (upload/download) + top processes by connection count + top CPU processes → `bandwidth_report.txt` on Desktop |
| 5 | `Botnet_Detection.ps1` | Windows (PowerShell) | Heuristic botnet/compromise check — flags high upload vs download, excessive established connections, processes with abnormal connection counts, and too many unique remote IPs → `Botnet_Analysis_Report.txt` |
| 6 | `Isp_Clean_Report.ps1` | Windows (PowerShell) | Consolidated "clean" diagnostic report for ISP support use — system info, IP config, bandwidth sample, top connections/processes, listening ports, firewall status → `ISP_Network_Report.txt` |
| 7 | `Network_Check.bat` | Windows (CMD) | Lightweight all-in-one report (systeminfo, ipconfig, netstat, tasklist, NIC info, Wi-Fi profiles, firewall, open ports) → `network_report.txt` on Desktop |
| 8 | `Bulk_IP_Address_Info_Lookup.py` | Python 3 | Reads IPs from `ips.txt`, queries ipinfo.io for geo/org/hostname info for each, writes results to `ip_results.csv` |
| 9 | `Basic_Terminal_Commands.txt` | Reference | Cheat sheet of Linux/Kali terminal, networking, Wi-Fi, enumeration, and pentest-tool commands |
| 10 | `Server_Forencis_Commands.txt` | Reference | Linux server forensics cheat sheet — binary verification, process inspection, persistence checks (cron/systemd), suspicious file hunting, SSH key/log review |
| 11 | `DDoS_Activity_Check_From_Customer_Side.txt` | Reference | ISP support playbook for triaging a customer suspected of DDoS/botnet activity — CPE health, connected devices, traffic pattern, malware, Wi-Fi security, PPPoE misuse, port forwarding, quick-fix checklist |

---

## 🧰 Requirements

| Tool/Script type | Requirements |
|---|---|
| `.ps1` (PowerShell) | Windows 10/11 or Windows Server, PowerShell 5.1+ (or PowerShell 7+). Run as **Administrator** for the admin/full modes. |
| `.sh` (Bash) | Linux with `bash`. `Web_Pentest_Automation.py`'s pentest script additionally needs `nmap`, `whatweb`, `nikto`, `sqlmap`, and `docker` installed and on `PATH`. |
| `.bat` | Windows CMD — no extra setup. |
| `.py` | Python 3.x + `pip install requests` for the bulk IP lookup script. |

PowerShell scripts may need execution policy relaxed for the session:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

---

## ▶️ Usage (after cloning)

```bash
git clone https://github.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit.git
cd VAPT_Network_Forensics_Diagnostic_Toolkit
```

- **PowerShell scripts:** right-click → *Run with PowerShell* (as Administrator), or:
  ```powershell
  .\Windows_Internal_Vapt_Automated_Script.ps1
  ```
- **Bash scripts:**
  ```bash
  chmod +x Linux_Internal_Vapt_Automated_Script.sh
  ./Linux_Internal_Vapt_Automated_Script.sh
  ```
  For the web pentest script (note: despite the `.py` name in this repo's upload, it's a Bash script — rename to `.sh` or run directly with `bash`):
  ```bash
  bash Web_Pentest_Automation.py https://target-you-are-authorized-to-test.com
  ```
- **Batch file:**
  ```cmd
  Network_Check.bat
  ```
- **Bulk IP lookup:** put IPs (one per line) into `ips.txt` next to the script, then:
  ```bash
  pip install requests
  python Bulk_IP_Address_Info_Lookup.py
  ```

---

## 🔗 Direct "Run Without Cloning" Links

These let you fetch and execute a script straight from GitHub in one line — handy on a box where you don't want to `git clone` first. **Read any script before piping it into a shell/interpreter** — that's a general security best practice for *any* remote script, including your own.

> Replace `main` below with your repo's actual default branch name if it isn't `main`.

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
bash <(curl -s https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Linux_Internal_Vapt_Automated_Script.sh)
```
```bash
bash <(curl -s https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Web_Pentest_Automation.py) https://target-you-are-authorized-to-test.com
```

### Python — run directly via curl
```bash
curl -s https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Bulk_IP_Address_Info_Lookup.py | python3
```
*(Make sure `ips.txt` exists in your current working directory first, since the script reads it from there.)*

### Windows CMD (`.bat`)
CMD can't pipe a remote file straight into execution the way PowerShell/Bash can, so download-then-run in one line instead:
```cmd
powershell -c "iwr https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Network_Check.bat -OutFile network_check.bat" && network_check.bat
```

### Reference / cheat-sheet files (view, don't execute)
- `Basic_Terminal_Commands.txt` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Basic_Terminal_Commands.txt
- `Server_Forencis_Commands.txt` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/Server_Forencis_Commands.txt
- `DDoS_Activity_Check_From_Customer_Side.txt` → https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main/DDoS_Activity_Check_From_Customer_Side.txt

---

## 📤 Output Locations

| Script | Output |
|---|---|
| Windows VAPT script | `vapt_report.txt` (current directory) |
| Linux VAPT script | `vapt_report.txt` (current directory) |
| Web pentest script | `pentest_report_<timestamp>/` folder (nmap.txt, whatweb.txt, nikto.txt, zap_report.html, sqlmap/) |
| Bandwidth check | `Desktop\bandwidth_report.txt` |
| Botnet detection | `Desktop\Botnet_Analysis_Report.txt` |
| ISP clean report | `Desktop\ISP_Network_Report.txt` |
| Network check (.bat) | `Desktop\network_report.txt` |
| Bulk IP lookup | `ip_results.csv` (current directory) |

---

## 📝 Notes

- All automation scripts intentionally pace command execution (configurable `$DELAY` / `DELAY` variable) so output is readable and to avoid overwhelming a live/production host during an engagement — adjust as needed.
- Reports may contain sensitive data (configs, `.env` contents, SSH keys, hashes, customer IPs) — store and share report files securely, and purge them when an engagement/audit is closed.
- Contributions/PRs welcome — please keep new scripts scoped to **authorized defensive diagnostics or sanctioned VAPT use**.

## 📄 License

Released under the MIT License. Use at your own risk.

---
<div align="center">⭐ If this helped you, please star the repo and share it!</div>
