# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 1: Replacing the Production File
# Section: 1.3 Running Processes
# Run on: VM 220
# Script 3 of chapter 1 in this part

set -euo pipefail

echo "===== VM220: WAZUH MANAGER LIVE PROCESS VERIFICATION ====="

echo
echo "--- 1. systemd service status ---"
systemctl status wazuh-manager.service --no-pager -l

echo
echo "--- 2. Actual Wazuh manager processes ---"
pgrep -a -f 'wazuh-(analysisd|remoted|logcollector|db|modulesd)' || true

echo
echo "--- 3. Service properties ---"
systemctl show wazuh-manager.service \
  -p Type -p ActiveState -p SubState -p MainPID \
  -p ControlPID -p ExecMainPID -p NRestarts -p Result

echo
echo "--- 4. Recent manager log entries ---"
tail -60 /var/ossec/logs/ossec.log

echo
echo "READ_ONLY_AUDIT=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
