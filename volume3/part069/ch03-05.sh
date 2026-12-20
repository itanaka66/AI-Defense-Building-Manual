# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 3: Having Wazuh Manager Load the Rules
# Section: 3.2 Recording the State Before the Reload
# Run on: VM 220
# Script 5 of chapter 3 in this part

set -uo pipefail

echo "===== VM220: PRE-ACTIVATION BASELINE ====="

echo
echo "--- 1. Manager service state ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p NRestarts -p ActiveEnterTimestamp

echo
echo "--- 2. Active Wazuh agents ---"
/var/ossec/bin/agent_control -l

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Current local rules hash ---"
sha256sum /var/ossec/etc/rules/local_rules.xml

echo
echo "BASELINE_ONLY=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
