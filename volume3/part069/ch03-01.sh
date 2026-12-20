# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 3: Having Wazuh Manager Load the Rules
# Section: 3.1 What a Reload Does
# Run on: VM 220
# Script 1 of chapter 3 in this part

set -uo pipefail

echo "===== VM220: WAZUH RULE RELOAD MECHANISM DISCOVERY ====="

echo
echo "--- 1. wazuh-control reload references ---"
grep -n -i -C 4 'reload' /var/ossec/bin/wazuh-control || true

echo
echo "--- 2. wazuh-control usage ---"
/var/ossec/bin/wazuh-control -h 2>&1 | head -80

echo
echo "--- 3. Current manager service state ---"
systemctl status wazuh-manager --no-pager -l | head -35

echo
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
echo "CONFIG_CHANGED=NO"
