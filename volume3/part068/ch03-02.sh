# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 3: Testing in the Isolated Environment
# Section: 3.2 Permissions of the Internal Configuration Files
# Run on: VM 220
# Script 2 of chapter 3 in this part

set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED WAZUH VALIDATION AS ROOT ====="

echo
echo "--- 1. Execution identity ---"
id

echo
echo "--- 2. Isolated options file permissions ---"
stat -c '%A %U:%G %a %n' \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf" \
  "$ROOT/etc/ossec.conf"

echo
echo "--- 3. Confirm XML declaration remains absent ---"
if head -c 20 "$ROOT/etc/ossec.conf" | grep -q '<?xml'; then
  echo "XML_DECLARATION_PRESENT=YES"
else
  echo "XML_DECLARATION_PRESENT=NO"
fi

echo
echo "--- 4. Run isolated analysisd test as root ---"
/var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "ANALYSISD_TEST_EXIT=$STATUS"
if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo
echo "--- 5. Isolated log tail ---"
tail -30 "$ROOT/logs/ossec.log" 2>/dev/null || true

echo
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
