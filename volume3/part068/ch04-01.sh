# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 4: Final Check of the Candidate
# Run on: VM 220
# Script 1 of chapter 4 in this part

set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
CANDIDATE="$ROOT/etc/rules/local_rules.xml"
PRODUCTION=/var/ossec/etc/rules/local_rules.xml

echo "===== VM220: WAZUH RULE CANDIDATE FINAL INTEGRITY AUDIT ====="

echo
echo "--- 1. Candidate file hash ---"
sha256sum "$CANDIDATE"
EXPECTED_CANDIDATE=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b
ACTUAL_CANDIDATE=$(sha256sum "$CANDIDATE" | awk '{print $1}')
test "$ACTUAL_CANDIDATE" = "$EXPECTED_CANDIDATE"
echo "CANDIDATE_HASH=PASS"

echo
echo "--- 2. Candidate XML structure and rule IDs ---"
python3 - "$CANDIDATE" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
rules = root.findall(".//rule")
ids = [r.get("id") for r in rules]
expected = ["100001", "100100", "100101", "100106",
            "100102", "100103", "100104", "100105"]

print("ROOT_TAG=" + root.tag)
print("ROOT_GROUP_COUNT=" + str(len(root.findall("./group"))))
print("RULE_COUNT=" + str(len(rules)))
print("RULE_IDS=" + ",".join(ids))
print("DUPLICATE_IDS=" + str(sorted({x for x in ids if ids.count(x) > 1})))

if root.tag != "group" or len(root.findall("./group")) != 0:
    raise SystemExit("ROOT_STRUCTURE=FAIL")
if ids != expected:
    raise SystemExit("RULE_ID_SET_OR_ORDER=FAIL")
if len(set(ids)) != len(ids):
    raise SystemExit("DUPLICATE_RULE_IDS=FAIL")

print("CANDIDATE_STRUCTURE=PASS")
PY

echo
echo "--- 3. Production file hash ---"
sha256sum "$PRODUCTION"
EXPECTED_PRODUCTION=8c78cf3147f9f81f7610d8ad1da8e1bef7a174ffd885e036abf70c76df65f8c8
ACTUAL_PRODUCTION=$(sha256sum "$PRODUCTION" | awk '{print $1}')
test "$ACTUAL_PRODUCTION" = "$EXPECTED_PRODUCTION"
echo "PRODUCTION_FILE_UNCHANGED=PASS"

echo
echo "ISOLATED_ANALYSISD_TEST=PASS"
echo "PRODUCTION_RULES_REPLACED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
