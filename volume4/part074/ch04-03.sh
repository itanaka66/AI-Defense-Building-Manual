# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 4: Restarting the Wazuh Manager
# Section: 4.2 Starting the Manager Once
# Run on: VM 220
# Script 3 of chapter 4 in this part

echo "===== 1. START WAZUH MANAGER (ONE TIME) ====="
START_TIME=$(date --iso-8601=seconds)
systemctl start wazuh-manager
START_RC=$?
echo "SYSTEMCTL_START_EXIT=$START_RC"

echo
echo "===== 2. MANAGER SERVICE STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== 3. API PROCESS STATUS ====="
pgrep -a -f 'wazuh-apid|wazuh_apid' || echo "NO API PROCESS FOUND"

echo
echo "===== 4. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 5. STARTUP JOURNAL ====="
journalctl -u wazuh-manager \
  --since "$START_TIME" \
  --no-pager -o short-iso |
tail -100

echo
echo "===== 6. START RESULT ====="
echo "SYSTEMCTL_START_EXIT=$START_RC"
echo "===== CHECK COMPLETE ====="
