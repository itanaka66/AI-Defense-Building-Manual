# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 2: Building the Isolated Environment
# Section: 2.2 Fixing the Directory Hierarchy
# Run on: VM 220
# Script 2 of chapter 2 in this part

set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: CORRECT ISOLATED CHROOT DIRECTORY LAYOUT ====="

test -f "$ROOT/var/ossec/etc/ossec.conf"
test -f "$ROOT/var/ossec/etc/rules/local_rules.xml"
test -d "$ROOT/var/ossec/ruleset/rules"
test ! -e "$ROOT/etc"

echo
echo "--- 1. Create expected top-level directories ---"
mkdir -p "$ROOT"/{etc,bin,ruleset,logs}

echo
echo "--- 2. Copy isolated configuration and local rules ---"
cp -a "$ROOT/var/ossec/etc/." "$ROOT/etc/"

echo
echo "--- 3. Copy standard ruleset ---"
cp -a "$ROOT/var/ossec/ruleset/." "$ROOT/ruleset/"

echo
echo "--- 4. Verify expected paths ---"
for p in \
  "$ROOT/etc/ossec.conf" \
  "$ROOT/etc/rules/local_rules.xml" \
  "$ROOT/etc/decoders/local_decoder.xml" \
  "$ROOT/ruleset/rules" \
  "$ROOT/ruleset/decoders"
do
  test -e "$p"
  stat -c '%F %U:%G %a %n' "$p"
done

echo
echo "--- 5. Verify candidate rule IDs ---"
python3 - "$ROOT/etc/rules/local_rules.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
print("ROOT_TAG=" + root.tag)
print("RULE_COUNT=" + str(len(root.findall("rule"))))
print("RULE_IDS=" + ",".join(x.attrib["id"] for x in root.findall("rule")))
PY

echo
echo "CHROOT_LAYOUT_CORRECTED=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
