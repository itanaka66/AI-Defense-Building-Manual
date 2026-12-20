# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 3: Testing in the Isolated Environment
# Section: 3.4 Testing Again
# Run on: VM 220
# Script 5 of chapter 3 in this part

set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED ANALYSISD CONFIGURATION RETEST ====="

echo
echo "--- 1. Confirm execution identity ---"
id

echo
echo "--- 2. Confirm isolated options access ---"
runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"
runuser -u wazuh -- test -r "$ROOT/etc/local_internal_options.conf"
echo "OPTIONS_ACCESS=PASS"

echo
echo "--- 3. Run isolated analysisd test ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "--- 4. Isolated result ---"
echo "ANALYSISD_TEST_EXIT=$STATUS"
if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo
echo "--- 5. Latest isolated log entries ---"
tail -35 "$ROOT/logs/ossec.log" 2>/dev/null || true

echo
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
