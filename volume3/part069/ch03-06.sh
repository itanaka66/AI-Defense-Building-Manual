# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 3: Having Wazuh Manager Load the Rules
# Section: 3.3 Performing One Reload
# Run on: VM 220
# Script 6 of chapter 3 in this part

set -uo pipefail

echo "===== VM220: APPROVED WAZUH MANAGER RELOAD ====="

echo
echo "--- 1. Execute approved reload ---"
systemctl reload wazuh-manager
RELOAD_EXIT=$?
echo "RELOAD_EXIT_STATUS=$RELOAD_EXIT"

echo
echo "--- 2. Manager service state ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p NRestarts -p ActiveEnterTimestamp

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Agent connectivity ---"
/var/ossec/bin/agent_control -l

echo
echo "MANAGER_RELOAD_REQUESTED=YES"
echo "MANAGER_RESTARTED_BY_OPERATOR=NO"
