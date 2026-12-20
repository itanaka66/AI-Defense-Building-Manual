# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 3: Testing in the Isolated Environment
# Section: 3.1 Removing the XML Declaration
# Run on: VM 220
# Script 1 of chapter 3 in this part

set -uo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
CONFIG="$ROOT/etc/ossec.conf"
BACKUP="$ROOT/etc/ossec.conf.pre-header-test"

echo "===== VM220: ISOLATED XML HEADER COMPATIBILITY TEST ====="

test "$(id -u)" -eq 0 || exit 10
test -f "$CONFIG" || exit 11
test ! -e "$BACKUP" || exit 12

echo
echo "--- 1. Preserve current isolated config ---"
cp -a "$CONFIG" "$BACKUP"

echo
echo "--- 2. Remove XML declaration from isolated config only ---"
python3 - "$CONFIG" <<'PY'
import sys
from pathlib import Path

p = Path(sys.argv[1])
data = p.read_bytes()
prefix = b"<?xml version='1.0' encoding='utf-8'?>\n"

if not data.startswith(prefix):
    raise SystemExit("UNEXPECTED_HEADER; NO_CHANGE")

p.write_bytes(data[len(prefix):])
print("XML_DECLARATION_REMOVED=YES")
PY

echo
echo "--- 3. Confirm XML remains valid ---"
python3 - "$CONFIG" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
print("XML_PARSE=PASS")
print("ROOT_TAG=" + root.tag)
PY

echo
echo "--- 4. Run isolated analysisd test ---"
: > "$ROOT/logs/ossec.log"
 /var/ossec/bin/wazuh-analysisd -t -D "$ROOT"
STATUS=$?

echo
echo "--- 5. Isolated result ---"
tail -30 "$ROOT/logs/ossec.log"
echo "ANALYSISD_TEST_EXIT=$STATUS"

if [ "$STATUS" -eq 0 ]; then
  echo "ISOLATED_ANALYSISD_TEST=PASS"
else
  echo "ISOLATED_ANALYSISD_TEST=FAIL"
fi

echo "ORIGINAL_ISOLATED_CONFIG_BACKUP=$BACKUP"
echo "PRODUCTION_CONFIG_MODIFIED=NO"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"

exit 0
