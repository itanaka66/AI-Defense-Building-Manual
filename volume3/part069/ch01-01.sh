# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 1: Replacing the Production File
# Section: 1.1 Replacing
# Run on: VM 220
# Script 1 of chapter 1 in this part

set -euo pipefail

PRODUCTION=/var/ossec/etc/rules/local_rules.xml
CANDIDATE=/tmp/wazuh-rule-validation-20261124/etc/rules/local_rules.xml
BACKUP=/var/ossec/etc/rules/local_rules.xml.backup-pre-repair-20261124
TEMP=/var/ossec/etc/rules/.local_rules.xml.replacement-20261124

EXPECTED_OLD=8c78cf3147f9f81f7610d8ad1da8e1bef7a174ffd885e036abf70c76df65f8c8
EXPECTED_NEW=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b

echo "===== VM220: AUTHORISED LOCAL RULES PRODUCTION REPLACEMENT ====="

test "$(id -u)" -eq 0
test -f "$PRODUCTION"
test -f "$CANDIDATE"
test ! -e "$BACKUP"
test ! -e "$TEMP"

echo
echo "--- 1. Verify source hashes ---"
test "$(sha256sum "$PRODUCTION" | awk '{print $1}')" = "$EXPECTED_OLD"
test "$(sha256sum "$CANDIDATE" | awk '{print $1}')" = "$EXPECTED_NEW"
echo "SOURCE_HASHES=PASS"

echo
echo "--- 2. Create metadata-preserving backup ---"
cp -a "$PRODUCTION" "$BACKUP"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = "$EXPECTED_OLD"
echo "BACKUP_CREATED=$BACKUP"
echo "BACKUP_HASH=PASS"

echo
echo "--- 3. Install validated candidate atomically ---"
install -o wazuh -g wazuh -m 660 "$CANDIDATE" "$TEMP"
test "$(sha256sum "$TEMP" | awk '{print $1}')" = "$EXPECTED_NEW"
mv -T "$TEMP" "$PRODUCTION"

echo
echo "--- 4. Verify production replacement ---"
stat -c '%A %U:%G %a %n' "$PRODUCTION" "$BACKUP"
sha256sum "$PRODUCTION" "$BACKUP"
test "$(sha256sum "$PRODUCTION" | awk '{print $1}')" = "$EXPECTED_NEW"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = "$EXPECTED_OLD"

python3 - "$PRODUCTION" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
rules = root.findall(".//rule")
ids = [r.get("id") for r in rules]

assert root.tag == "group"
assert len(ids) == 8
assert len(ids) == len(set(ids))

print("PRODUCTION_XML_PARSE=PASS")
print("PRODUCTION_RULE_COUNT=" + str(len(ids)))
print("PRODUCTION_RULE_IDS=" + ",".join(ids))
PY

echo
echo "PRODUCTION_REPLACEMENT=PASS"
echo "BACKUP_PRESERVED=YES"
echo "WAZUH_MANAGER_RESTARTED=NO"
echo "WAZUH_MANAGER_RELOADED=NO"
