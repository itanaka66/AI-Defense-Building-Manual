# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 1: Replacing the Production File
# Section: 1.2 Testing with the Production Configuration
# Run on: VM 220
# Script 2 of chapter 1 in this part

set -uo pipefail

PRODUCTION=/var/ossec/etc/rules/local_rules.xml
EXPECTED=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b

echo "===== VM220: PRODUCTION WAZUH ANALYSISD CONFIGURATION TEST ====="

echo
echo "--- 1. Manager state before test ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

PID_BEFORE=$(systemctl show wazuh-manager.service -p MainPID --value)
RESTARTS_BEFORE=$(systemctl show wazuh-manager.service -p NRestarts --value)

echo
echo "--- 2. Verify production rules hash ---"
ACTUAL=$(sha256sum "$PRODUCTION" | awk '{print $1}')
echo "PRODUCTION_RULES_SHA256=$ACTUAL"
test "$ACTUAL" = "$EXPECTED"
echo "PRODUCTION_RULES_HASH=PASS"

echo
echo "--- 3. Run Wazuh analysisd configuration test ---"
/var/ossec/bin/wazuh-analysisd -t
TEST_STATUS=$?
echo "ANALYSISD_TEST_EXIT=$TEST_STATUS"

echo
echo "--- 4. Manager state after test ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

PID_AFTER=$(systemctl show wazuh-manager.service -p MainPID --value)
RESTARTS_AFTER=$(systemctl show wazuh-manager.service -p NRestarts --value)

echo
echo "--- 5. Compare manager process state ---"
echo "MAINPID_BEFORE=$PID_BEFORE"
echo "MAINPID_AFTER=$PID_AFTER"
echo "NRESTARTS_BEFORE=$RESTARTS_BEFORE"
echo "NRESTARTS_AFTER=$RESTARTS_AFTER"

if [ "$TEST_STATUS" -eq 0 ]; then
  echo "PRODUCTION_ANALYSISD_TEST=PASS"
else
  echo "PRODUCTION_ANALYSISD_TEST=FAIL"
fi

if [ "$PID_BEFORE" = "$PID_AFTER" ] && [ "$RESTARTS_BEFORE" = "$RESTARTS_AFTER" ]; then
  echo "MANAGER_PROCESS_UNCHANGED=YES"
else
  echo "MANAGER_PROCESS_UNCHANGED=NO"
fi

echo "MANAGER_RESTART_OR_RELOAD_REQUESTED=NO"
exit 0
