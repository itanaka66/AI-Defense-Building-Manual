# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 4: Restarting the Wazuh Manager
# Section: 4.1 Trying the API on Its Own
# Run on: VM 220
# Script 2 of chapter 4 in this part

echo "===== 1. DIAGNOSTIC PROCESS STATUS ====="
ps -p 221957,221959,221960,221963,221966 \
  -o pid,ppid,user,stat,comm 2>/dev/null || true

echo
echo "===== 2. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 3. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s\n' |
sort

echo
echo "===== 4. WAZUH MANAGER STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== CHECK COMPLETE ====="
