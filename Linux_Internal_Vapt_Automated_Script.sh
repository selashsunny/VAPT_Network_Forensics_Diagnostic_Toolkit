#!/bin/bash

# =============================
# CONFIGURATION
# =============================
DELAY=120   # seconds per command
LOG_FILE="vapt_report.txt"

RED="\e[31m"
YELLOW="\e[33m"
GREEN="\e[32m"
NC="\e[0m"

# =============================
# USER OPTION
# =============================
echo "Select Scan Mode:"
echo "1) Non-sudo commands only"
echo "2) Sudo commands only"
echo "3) Full scan (both)"
read -p "Enter choice [1-3]: " MODE

# =============================
# TIMER FUNCTION
# =============================
countdown() {
    secs=$1
    while [ $secs -gt 0 ]; do
        printf "\r⏳ Next command in %02d:%02d " $((secs/60)) $((secs%60))
        sleep 1
        secs=$((secs-1))
    done
    echo ""
}

# =============================
# RUN COMMAND FUNCTION
# =============================
run_cmd() {
    echo -e "\n${YELLOW}[*] Running: $1${NC}" | tee -a $LOG_FILE
    eval "$1" 2>&1 | tee -a $LOG_FILE
    echo -e "${GREEN}[✓] Completed${NC}" | tee -a $LOG_FILE
    countdown $DELAY
}

# =============================
# COMMAND LISTS
# =============================

NON_SUDO_CMDS=(
"whoami"
"id"
"cut -d: -f1,3,4,6,7 /etc/passwd"
"lastlog | head"
"sshd -T"
"ss -tulnp"
"lsof -i -P -n"
"cat /etc/os-release"
"uname -r"
"ls -la /var/www/html"
"ls -la /var/www/html/backend"
"cat /var/www/html/backend/.env"
"grep -Ri password /var/www/html/backend"
"curl -k -i https://ip/special_plan/data"
"curl -k -I https://ip/.env"
"curl -k -I https://ip/.git/config"
"curl -k https://ip/../../../../etc/passwd"
"curl -k -X POST https://ip/login -d 'email=admin\' OR 1=1--&password=test'"
"curl -k -I https://ip"
"ls /etc/nginx/"
"ls /etc/apache2/"
"ls /etc/mysql/"
"ls /etc/postgresql/"
"openssl s_client -connect localhost:443 -servername yourdomain.com </dev/null 2>/dev/null | openssl x509 -noout -dates"
"ls -l /var/log"
"crontab -l"
"docker ps -a"
"docker images"
)

SUDO_CMDS=(
"sudo -l"
"sudo cat /etc/ssh/sshd_config"
"sudo apt update && apt list --upgradable"
"sudo tail -n 50 /var/log/nginx/access.log"
"sudo iptables -L -n -v"
"sudo nft list ruleset"
"sudo ufw status verbose"
"sudo systemctl status rsyslog auditd"
"sudo ausearch -m USER_LOGIN -ts today"
"sudo ls -la /etc/cron.*"
"sudo apt install rkhunter chkrootkit -y"
"sudo rkhunter --check"
"sudo chkrootkit"
"sudo apt install aide -y"
)

# =============================
# CALCULATE TIME
# =============================
if [ "$MODE" == "1" ]; then
    TOTAL_COMMANDS=${#NON_SUDO_CMDS[@]}
elif [ "$MODE" == "2" ]; then
    TOTAL_COMMANDS=${#SUDO_CMDS[@]}
else
    TOTAL_COMMANDS=$((${#NON_SUDO_CMDS[@]} + ${#SUDO_CMDS[@]}))
fi

TOTAL_TIME=$((TOTAL_COMMANDS * DELAY))

clear

echo "========================================="
echo "  INTERNAL VAPT AUTOMATION SCRIPT"
echo "========================================="
echo "Selected Mode: $MODE"
echo "Delay per command: $DELAY seconds"
echo "Total commands: $TOTAL_COMMANDS"
echo "Estimated total time: $TOTAL_TIME seconds (~$((TOTAL_TIME/60)) minutes)"
echo "Log file: $LOG_FILE"
echo "========================================="
sleep 3

# =============================
# EXECUTION
# =============================

if [ "$MODE" == "1" ] || [ "$MODE" == "3" ]; then
    for cmd in "${NON_SUDO_CMDS[@]}"; do
        run_cmd "$cmd"
    done
fi

if [ "$MODE" == "2" ] || [ "$MODE" == "3" ]; then
    for cmd in "${SUDO_CMDS[@]}"; do
        run_cmd "$cmd"
    done
fi


echo -e "\n${GREEN}✅ VAPT Scan Completed. Check $LOG_FILE${NC}"
