# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 3: Having Wazuh Manager Load the Rules
# Section: 3.4 Agent and Rule State
# Run on: VM 220
# Script 7 of chapter 3 in this part

set -uo pipefail

echo "===== VM220: POST-RELOAD AGENT AND RULE STATUS ====="

sleep 15

echo
echo "--- 1. Manager service ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager -p NRestarts -p ActiveState -p SubState

echo
echo "--- 2. Agent connectivity ---"
/var/ossec/bin/agent_control -l

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Recent Wazuh manager errors ---"
grep -iE 'error|critical|invalid|failed|local_rules' \
  /var/ossec/logs/ossec.log | tail -40 || true

echo
echo "READ_ONLY_CHECK=YES"
