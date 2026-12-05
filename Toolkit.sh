#!/usr/bin/env bash
grep -q "$(printf '\r')" "$0" 2>/dev/null && { tr -d '\r' <"$0" >"$0.tmp" && cat "$0.tmp" >"$0"; rm -f "$0.tmp"; exec bash "$0" "$@"; } # auto-fix Windows line endings
# =============================================================================
#  VAPT & Network Forensics Diagnostic Toolkit — one menu for every tool here
#  Works on: Linux, macOS, Windows (Git Bash / MSYS2 / WSL)
#  Usage:    ./Toolkit.sh            (or double-click Toolkit.bat on Windows)
# =============================================================================

# This script needs bash. If it was run with `sh Toolkit.sh` (or double-clicked
# in a way that invokes a plain POSIX shell), fail with a clear message instead
# of a confusing syntax error partway through the file.
if [ -z "${BASH_VERSION:-}" ]; then
  echo "This script needs bash."
  echo "Run it with:   bash Toolkit.sh"
  echo "Or:            chmod +x Toolkit.sh && ./Toolkit.sh"
  exit 1
fi

# Works from a cloned folder OR straight from GitHub:  bash <(curl -s <raw-url>/Toolkit.sh)
if [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)" || SCRIPT_DIR="$PWD"
else
  SCRIPT_DIR="$PWD"
fi
WORK_DIR="$SCRIPT_DIR"   # where reports / ips.txt live
if [ -n "${TOOLKIT_WORKDIR:-}" ]; then
  WORK_DIR="$(cygpath -u "$TOOLKIT_WORKDIR" 2>/dev/null || wslpath -u "$TOOLKIT_WORKDIR" 2>/dev/null || echo "$TOOLKIT_WORKDIR")"
  [ -d "$WORK_DIR" ] || WORK_DIR="$SCRIPT_DIR"
fi
cd "$SCRIPT_DIR" 2>/dev/null || true

# ---------- look & feel -----------------------------------------------------
# Env switches:  NO_COLOR=1 (no colours)  TOOLKIT_COLOR=1 (force colours)
#                TOOLKIT_ASCII=1 (plain ASCII boxes for old terminals)
# Colour palette matches Toolkit.bat exactly, so both launchers look the same.
W=60   # inner width of the status box

USE_COLOR=1
{ [ ! -t 1 ] && [ "${TOOLKIT_COLOR:-0}" != 1 ]; } && USE_COLOR=0
[ -n "${NO_COLOR:-}" ] && USE_COLOR=0

if [ "$USE_COLOR" = 1 ]; then
  R=$'\e[0m'; B=$'\e[1m'; DIM=$'\e[90m'
  C1=$'\e[96m'; C2=$'\e[36m'; C3=$'\e[94m'
  KEY=$'\e[93m'; GRN=$'\e[92m'; RED=$'\e[91m'; YLW=$'\e[33m'
  ACC="$C2"
else
  R=""; B=""; DIM=""; C1=""; C2=""; C3=""; KEY=""; GRN=""; RED=""; YLW=""; ACC=""
fi

if [ "${TOOLKIT_ASCII:-0}" = 1 ]; then
  TL='+'; TR='+'; BL='+'; BR='+'; H='-'; V='|'; DOT='*'; ARW='>'; OKM='v'; ERM='x'; WRM='!'; PRM='>'; ENT='<enter>'
else
  TL='╭'; TR='╮'; BL='╰'; BR='╯'; H='─'; V='│'; DOT='●'; ARW='▸'; OKM='✔'; ERM='✘'; WRM='▲'; PRM='❯'; ENT='↵'
fi

ok()   { printf "  %s%s%s %s\n" "$GRN" "$OKM" "$R" "$*"; }
warn() { printf "  %s%s%s %s\n" "$YLW" "$WRM" "$R" "$*"; }
err()  { printf "  %s%s%s %s\n" "$RED" "$ERM" "$R" "$*"; }
pause(){ printf "\n  %s%s Press Enter to return to the menu%s " "$DIM" "$ENT" "$R"; read -r _; }

rep_char() { local n=$1 c=$2 s; printf -v s '%*s' "$n" ''; printf '%s' "${s// /$c}"; }
strip_ansi() { printf '%s' "$1" | sed $'s/\x1b\\[[0-9;]*m//g'; }
trunc() {  # trunc "text" max  -> keeps the END of long paths
  local t="$1" m=$2
  if [ "${#t}" -gt "$m" ]; then printf '…%s' "${t: -$((m-1))}"; else printf '%s' "$t"; fi
}

box_top() { printf "  %s%s%s%s%s\n" "$DIM" "$TL" "$(rep_char $((W+2)) "$H")" "$TR" "$R"; }
box_bot() { printf "  %s%s%s%s%s\n" "$DIM" "$BL" "$(rep_char $((W+2)) "$H")" "$BR" "$R"; }
box_row() {  # box_row "text with colours"  (pads using the visible length)
  local plain len pad
  plain="$(strip_ansi "$1")"
  plain="${plain//●/x}"; plain="${plain//·/x}"; plain="${plain//…/x}"
  len=${#plain}; pad=$((W-len)); [ "$pad" -lt 0 ] && pad=0
  printf "  %s%s%s %s%*s %s%s%s\n" "$DIM" "$V" "$R" "$1" "$pad" "" "$DIM" "$V" "$R"
}

section() {  # section "TITLE"
  local t="$1" n=$((W-${#1}-1))
  [ "$n" -lt 1 ] && n=1
  printf "  %s%s%s %s%s%s %s%s\n" "$DIM" "$H$H" "$R" "$B$ACC" "$t" "$R$DIM" "$(rep_char "$n" "$H")" "$R"
}
title_bar() {  # title_bar "Running something"
  local t="$1" n=$((W-${#1}-4))
  [ "$n" -lt 3 ] && n=3
  echo
  printf "  %s%s%s%s %s%s %s%s%s\n" "$B" "$C1" "$H$H" "$R" "$B$C2" "$t" "$R$C3" "$(rep_char "$n" "$H")" "$R"
  echo
}
item() {  # item KEY "Label" "description" [off]
  printf "   %s[%2s]%s  %s%-32s%s %s%s%s\n" "$KEY" "$1" "$R" "$B" "$2" "$R" "$DIM" "$3" "$R"
}
chip() {  # chip good|bad|warn "label" "value"
  local c="$GRN"; [ "$1" = bad ] && c="$RED"; [ "$1" = warn ] && c="$YLW"
  printf "%s%s%s %s%s%s %s" "$c" "$DOT" "$R" "$DIM" "$2" "$R" "$3"
}

print_banner() {
  echo
  printf "  %s%s%s\n" "$B$C1" "█   █  ▄▀▄  █▀▀▄  ▀▀█▀▀   ▀▀█▀▀ ▄▀▀▀▄ ▄▀▀▀▄ █     █  ▄▀ ▀▀█▀▀ ▀▀█▀▀" "$R"
  printf "  %s%s%s\n" "$B$C2" " █ █  █▀▀▀█ █▀▀▀    █       █   █   █ █   █ █     █▀▀▄    █     █" "$R"
  printf "  %s%s%s\n" "$B$C3" "  ▀   ▀   ▀ ▀       ▀       ▀   ▀▀▀▀▀ ▀▀▀▀▀ ▀▀▀▀▀ ▀   ▀ ▀▀▀▀▀   ▀" "$R"
  printf "  %sOne menu for every tool here — Windows · Linux · macOS%s\n\n" "$DIM" "$R"
  printf "  %sThis Tool Is Made By Selash Sunny%s\n\n" "$DIM" "$R"
}

# ---------- OS detection -----------------------------------------------------
detect_os() {
  case "$(uname -s 2>/dev/null)" in
    Linux*)
      if grep -qi microsoft /proc/version 2>/dev/null; then OS="linux"; OS_LABEL="Linux (WSL)"
      else OS="linux"; OS_LABEL="Linux"; fi ;;
    Darwin*)               OS="mac";     OS_LABEL="macOS" ;;
    MINGW*|MSYS*|CYGWIN*)  OS="windows"; OS_LABEL="Windows (Git Bash)" ;;
    *)                     OS="unknown"; OS_LABEL="Unknown" ;;
  esac
  HAS_PWSH=0; command -v powershell.exe >/dev/null 2>&1 && HAS_PWSH=1
  HAS_CMD=0;  command -v cmd.exe >/dev/null 2>&1 && HAS_CMD=1
}

# ---------- Python (only needed for the bulk IP lookup) ----------------------
PY=""
find_python() {
  for c in python3 python py; do
    if command -v "$c" >/dev/null 2>&1 &&
       "$c" -c 'import sys; sys.exit(0 if sys.version_info >= (3,6) else 1)' >/dev/null 2>&1; then
      PY="$c"; return 0
    fi
  done
  PY=""; return 1
}

PY_VER=""
refresh_status() {
  if find_python >/dev/null 2>&1; then PY_VER="$("$PY" --version 2>&1 | awk '{print $2}')"; else PY_VER=""; fi
}

# ---------- repo inventory ----------------------------------------------------
# Names exactly as they appear in the GitHub repo (some contain spaces).
REPO_RAW="${TOOLKIT_RAW:-https://raw.githubusercontent.com/selashsunny/VAPT_Network_Forensics_Diagnostic_Toolkit/main}"
CACHE_DIR="${TMPDIR:-/tmp}/vapt_toolkit"
SCRIPTS=(
  "Windows_Internal_Vapt_Automated_Script.ps1" "Bandwidth_Check.ps1" "Botnet_Detection.ps1"
  "Isp_Clean_Report.ps1" "Network_Check.bat" "Linux_Internal_Vapt_Automated_Script.sh"
  "Web Pentest Automation.py" "Bulk IP Address Info Lookup.py" "Basic Terminal Commands.txt"
  "Server Forencis Commands.txt" "DDoS Activity Check From Customer Side.txt"
)

# local copy next to this script? (accepts the spaced name or an underscore name)
local_path() {
  local n="$1" a="${1// /_}"
  [ -f "$SCRIPT_DIR/$n" ] && { printf '%s' "$SCRIPT_DIR/$n"; return 0; }
  [ -f "$SCRIPT_DIR/$a" ] && { printf '%s' "$SCRIPT_DIR/$a"; return 0; }
  return 1
}
count_scripts_found() {
  local n=0 f
  for f in "${SCRIPTS[@]}"; do local_path "$f" >/dev/null && n=$((n+1)); done
  echo "$n"
}

# ---------- windows path helper (WSL / Git Bash / Cygwin) --------------------
to_win_path() {
  if command -v wslpath >/dev/null 2>&1; then wslpath -w "$1" 2>/dev/null || echo "$1"
  elif command -v cygpath >/dev/null 2>&1; then cygpath -w "$1" 2>/dev/null || echo "$1"
  else echo "$1"; fi
}

# get_script NAME -> prints a usable path. Uses the local copy if there is one,
# otherwise downloads the latest version from GitHub into a temp folder.
get_script() {
  local n="$1" p url dest
  if p="$(local_path "$n")"; then printf '%s' "$p"; return 0; fi
  mkdir -p "$CACHE_DIR" 2>/dev/null || { printf '  cannot create %s\n' "$CACHE_DIR" >&2; return 1; }
  dest="$CACHE_DIR/${n// /_}"; url="$REPO_RAW/${n// /%20}"
  rm -f "$dest"
  printf '  %sFetching %s from GitHub...%s\n' "$DIM" "$n" "$R" >&2
  if command -v curl >/dev/null 2>&1; then curl -fsSL "$url" -o "$dest" 2>/dev/null
  elif command -v wget >/dev/null 2>&1; then wget -qO "$dest" "$url" 2>/dev/null
  elif [ "$HAS_PWSH" = 1 ]; then
    powershell.exe -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; iwr -UseBasicParsing '$url' -OutFile '$(to_win_path "$dest")'" >/dev/null 2>&1
  fi
  if [ ! -s "$dest" ]; then
    printf '  %s%s%s Could not download %s (offline, or file not in the repo)\n' "$RED" "$ERM" "$R" "$n" >&2
    return 1
  fi
  case "$n" in *.sh|*.py|*.txt|*.md) tr -d '\r' <"$dest" >"$dest.tmp" && mv "$dest.tmp" "$dest" ;; esac
  printf '%s' "$dest"
}

view_file() {
  local p; p="$(get_script "$1")" || return
  if command -v less >/dev/null 2>&1; then less "$p"; else cat "$p"; fi
}

confirm_authorized() {
  echo
  printf "  %s%s%s%s\n" "$B" "$YLW" "$(rep_char $((W+2)) "$H")" "$R"
  printf "  %s%s %s  AUTHORIZATION CHECK%s\n" "$B" "$YLW" "$WRM" "$R"
  printf "  %s%s%s%s\n" "$B" "$YLW" "$(rep_char $((W+2)) "$H")" "$R"
  printf "  %sThis runs privileged recon / scanning commands.%s\n" "$YLW" "$R"
  printf "  %sOnly use it on systems or networks you own, or are%s\n" "$YLW" "$R"
  printf "  %sexplicitly authorized to test or audit.%s\n" "$YLW" "$R"
  echo
  read -r -p "  Type YES to confirm you are authorized: " ans
  [ "$ans" = "YES" ]
}

# ---------- actions ------------------------------------------------------------
run_linux_vapt() {
  [ "$OS" = linux ] || [ "$OS" = mac ] || { err "Linux/macOS only - run this on a Linux or macOS host."; return; }
  confirm_authorized || { err "Aborted."; return; }
  local p; p="$(get_script Linux_Internal_Vapt_Automated_Script.sh)" || return
  ( cd "$WORK_DIR" && bash "$p" )
  ok "Scan finished - see $WORK_DIR/vapt_report.txt"
}

run_web_pentest() {
  [ "$OS" = linux ] || [ "$OS" = mac ] || { err "Linux/macOS only - run this on a Linux or macOS host."; return; }
  for t in nmap whatweb nikto sqlmap docker; do
    command -v "$t" >/dev/null 2>&1 || warn "$t not found on PATH - that stage will fail."
  done
  confirm_authorized || { err "Aborted."; return; }
  read -r -p "  Target URL (https://...): " target
  [ -z "$target" ] && { err "No target given."; return; }
  local p; p="$(get_script "Web Pentest Automation.py")" || return
  # despite the .py name, this file is a Bash script (see repo README)
  ( cd "$WORK_DIR" && bash "$p" "$target" )
  ok "Pentest pipeline finished."
}

run_ps1() {
  [ "$HAS_PWSH" = 1 ] || { err "powershell.exe not found on PATH."; return; }
  confirm_authorized || { err "Aborted."; return; }
  local p; p="$(get_script "$1")" || return
  ( cd "$WORK_DIR" && powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(to_win_path "$p")" )
  ok "Finished $1"
}

run_bat() {
  [ "$HAS_CMD" = 1 ] || { err "cmd.exe not found on PATH."; return; }
  local p; p="$(get_script "$1")" || return
  ( cd "$WORK_DIR" && cmd.exe /c "$(to_win_path "$p")" )
  ok "Finished $1"
}

run_bulk_ip() {
  find_python || { err "Python 3 was not found on PATH."; return; }
  local p; p="$(get_script "Bulk IP Address Info Lookup.py")" || return
  if [ ! -f "$WORK_DIR/ips.txt" ]; then
    warn "ips.txt not found in $WORK_DIR"
    read -r -p "  Create an empty one to edit now? [Y/n] " yn
    case "${yn:-Y}" in
      [Yy]*) : > "$WORK_DIR/ips.txt"; "${EDITOR:-nano}" "$WORK_DIR/ips.txt" ;;
      *) return ;;
    esac
  fi
  ( cd "$WORK_DIR" && "$PY" "$p" )
  ok "Lookup finished - see $WORK_DIR/ip_results.csv"
}

health_check() {
  title_bar "Environment check"
  refresh_status
  printf "  %s%-16s%s %s\n" "$DIM" "System" "$R" "$OS_LABEL"
  if [ -n "$PY_VER" ]; then ok "$(printf '%-14s' Python) $PY_VER  ${DIM}($PY)${R}"; else warn "$(printf '%-14s' Python) not found  ${DIM}(only needed for Bulk IP lookup)${R}"; fi
  [ "$HAS_PWSH" = 1 ] && ok "$(printf '%-14s' PowerShell) available" || warn "$(printf '%-14s' PowerShell) not on PATH  ${DIM}(needed for the .ps1 tools)${R}"
  [ "$HAS_CMD" = 1 ]  && ok "$(printf '%-14s' "CMD (.bat)") available" || warn "$(printf '%-14s' "CMD (.bat)") not on PATH"
  echo
  section "SCRIPTS"
  local f
  for f in "${SCRIPTS[@]}"; do
    local_path "$f" >/dev/null && ok "$f" || warn "$f ${DIM}(not local - fetched from GitHub when used)${R}"
  done
}

goodbye() {
  echo
  printf '  %s%s%s  Stay authorized, stay safe - see you!\n\n' "$B$C1" "$OKM" "$R"
  exit 0
}

# ---------- menu -------------------------------------------------------------
draw_menu() {
  clear 2>/dev/null || printf '\033c'
  print_banner

  local oschip pychip scrchip found total
  found="$(count_scripts_found)"; total="${#SCRIPTS[@]}"
  oschip="$(chip good OS "$OS_LABEL")"
  if [ -n "$PY_VER" ]; then pychip="$(chip good Python "$PY_VER")"; else pychip="$(chip warn Python "not found")"; fi
  if [ "$found" = "$total" ]; then scrchip="$(chip good Scripts "$found/$total local")"
  else scrchip="$(chip good Scripts "$found/$total local, rest fetched online")"; fi

  box_top
  box_row "$oschip    $pychip"
  box_row "$scrchip"
  box_row "$(chip good Folder "$(trunc "$SCRIPT_DIR" 46)")"
  box_bot
  echo

  section "ACTIVE SCANS & TOOLS"
  if [ "$OS" = linux ] || [ "$OS" = mac ]; then
    item 1 "Internal VAPT scan" "Linux — non-sudo / sudo / full"
    item 2 "Web app pentest pipeline" "nmap, nikto, zap, sqlmap"
  else
    item 1 "Internal VAPT scan" "Linux / macOS only" off
    item 2 "Web app pentest pipeline" "Linux / macOS only" off
  fi
  if [ "$OS" = windows ] || [ "$HAS_PWSH" = 1 ]; then
    item 3 "Internal VAPT scan" "Windows — PowerShell, admin recommended"
    item 4 "Bandwidth check" "upload/download sample + top processes"
    item 5 "Botnet detection" "heuristic compromise check"
    item 6 "ISP clean report" "consolidated support diagnostic"
  else
    item 3 "Internal VAPT scan" "Windows only (needs powershell.exe)" off
    item 4 "Bandwidth check" "Windows only" off
    item 5 "Botnet detection" "Windows only" off
    item 6 "ISP clean report" "Windows only" off
  fi
  if [ "$OS" = windows ] || [ "$HAS_CMD" = 1 ]; then
    item 7 "Quick network check" "systeminfo, ipconfig, firewall (.bat)"
  else
    item 7 "Quick network check" "Windows only (needs cmd.exe)" off
  fi
  item 8 "Bulk IP info lookup" "ipinfo.io geo/org lookup, needs Python"
  echo
  section "REFERENCE"
  item 9  "Server forensics cheat sheet" "binaries, persistence, SSH, logs"
  item 10 "Basic terminal commands" "Linux/Kali quick reference"
  item 11 "DDoS triage playbook" "customer-side root-cause checklist"
  item 12 "README" ""
  echo
  section "SETUP"
  item 13 "Environment check" "python, shells, files present"
  echo
  item 0 "Exit" ""
  echo
  printf "  %s%s%s Choose %s[0-13]%s: " "$ACC" "$PRM" "$R" "$DIM" "$R"
}

main() {
  detect_os
  refresh_status
  while true; do
    draw_menu
    read -r choice || break
    case "$choice" in
      1) title_bar "Internal VAPT scan (Linux)";       run_linux_vapt ;;
      2) title_bar "Web app pentest pipeline";         run_web_pentest ;;
      3) title_bar "Internal VAPT scan (Windows)";     run_ps1 Windows_Internal_Vapt_Automated_Script.ps1 ;;
      4) title_bar "Bandwidth check";                  run_ps1 Bandwidth_Check.ps1 ;;
      5) title_bar "Botnet detection";                 run_ps1 Botnet_Detection.ps1 ;;
      6) title_bar "ISP clean report";                 run_ps1 Isp_Clean_Report.ps1 ;;
      7) title_bar "Quick network check";              run_bat Network_Check.bat ;;
      8) title_bar "Bulk IP info lookup";               run_bulk_ip ;;
      9) view_file "Server Forencis Commands.txt" ;;
      10) view_file "Basic Terminal Commands.txt" ;;
      11) view_file "DDoS Activity Check From Customer Side.txt" ;;
      12) view_file README.md ;;
      13) health_check ;;
      0|q|Q|exit) goodbye ;;
      *) echo; warn "Invalid choice: '$choice' — pick a number from the menu" ;;
    esac
    pause
    refresh_status
  done
}

main "$@"
