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
