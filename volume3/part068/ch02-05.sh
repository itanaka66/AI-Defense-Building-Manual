# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 2: Building the Isolated Environment
# Section: 2.4 Creating etc/shared
# Run on: VM 220
# Script 5 of chapter 2 in this part

set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
ANALYSISD=/var/ossec/bin/wazuh-analysisd

echo "===== VM220: RETEST WITH ISOLATED SHARED CONFIG DIRECTORY ====="

echo
echo "--- 1. Create isolated shared directory ---"
mkdir -p "$ROOT/etc/shared"
chmod 0750 "$ROOT/etc/shared"
stat -c '%F %U:%G %a %n' "$ROOT/etc/shared"

echo
echo "--- 2. Run isolated analysisd test ---"
"$ANALYSISD" -t -D "$ROOT"
TEST_STATUS=$?

echo
echo "--- 3. Isolated log result ---"
if [ -f "$ROOT/logs/ossec.log" ]; then
  tail -40 "$ROOT/logs/ossec.log"
fi

echo
echo "--- 4. Generated shared config metadata ---"
if [ -f "$ROOT/etc/shared/ar.conf" ]; then
  stat -c '%F %U:%G %a %s bytes %n' "$ROOT/etc/shared/ar.conf"
else
  echo "AR_CONF_NOT_CREATED"
fi

echo
echo "ISOLATED_ANALYSISD_TEST_EXIT=$TEST_STATUS"
if [ "$TEST_STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
