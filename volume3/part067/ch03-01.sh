# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 3: Creating a Fixed Candidate
# Section: 3.2 Creating the Candidate File
# Run on: VM 220
# Script 1 of chapter 3 in this part

set -euo pipefail

SOURCE=/var/ossec/etc/rules/local_rules.xml
CANDIDATE=/tmp/local_rules.xml.candidate-20261124

echo "===== VM220: BUILD AND VALIDATE REPAIRED RULES CANDIDATE ====="

test -f "$SOURCE"
test ! -e "$CANDIDATE"

python3 - "$SOURCE" "$CANDIDATE" <<'PY'
import sys
from pathlib import Path

src = Path(sys.argv[1])
dst = Path(sys.argv[2])
s = src.read_text()

def replace_once(old, new, label):
    global s
    count = s.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: {label}: expected 1 occurrence, found {count}")
    s = s.replace(old, new, 1)

replace_once(
    '<group name="local,syslog,sshd,">',
    '<group name="local,">',
    'root group'
)

replace_once(
    '</group>\n\n<group name="local,postgresql,">',
    '',
    'merge top-level groups'
)

replace_once(
    '<group>authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>',
    '<group>syslog,sshd,authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>',
    'SSH group preservation'
)

replace_once(
    '<description>PostgreSQL sanitized JSON event base rule</description>',
    '<description>PostgreSQL sanitized JSON event base rule</description>\n    <group>postgresql,</group>',
    'PostgreSQL base group preservation'
)

replace_once(
    '<same_source_ip />',
    '<same_srcip />',
    'same source IP syntax'
)

dst.write_text(s)
print("CANDIDATE_CREATED=" + str(dst))
PY

echo
echo "--- 1. XML parse ---"
python3 - "$CANDIDATE" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
print("XML_PARSE=VALID")
print("ROOT_TAG=" + root.tag)
print("ROOT_GROUP_NAME=" + root.attrib.get("name", ""))
rules = root.findall("rule")
print("RULE_COUNT=" + str(len(rules)))
print("RULE_IDS=" + ",".join(r.attrib["id"] for r in rules))
PY

echo
echo "--- 2. Group and correlation syntax ---"
grep -nE '<group|</group>|same_srcip|same_source_ip' "$CANDIDATE"

echo
echo "--- 3. Candidate integrity ---"
sha256sum "$SOURCE" "$CANDIDATE"
stat -c '%s bytes %a %n' "$SOURCE" "$CANDIDATE"

echo
echo "CANDIDATE_VALIDATION_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
