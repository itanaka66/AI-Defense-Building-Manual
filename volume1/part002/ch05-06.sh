# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.6 Validating the Rules
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 5 in this part

qm guest exec 220 -- bash -c '
echo "===== XML STRUCTURE VALIDATION ====="
python3 - <<'"'"'PY'"'"'
from pathlib import Path
import xml.etree.ElementTree as ET

content = Path("/var/ossec/etc/rules/local_rules.xml").read_text()
root = ET.fromstring("<config_root>\n" + content + "\n</config_root>")

rules = {
    rule.get("id"): rule
    for rule in root.findall(".//rule")
}

expected = ["100100", "100101", "100102", "100103", "100104", "100105"]

for rule_id in expected:
    if rule_id not in rules:
        raise SystemExit(f"FAIL: missing rule {rule_id}")
    print(f"PASS: rule {rule_id}")

print("PASS: XML structure is valid")
PY

echo
echo "===== WAZUH MANAGER CONFIGURATION TEST ====="
/var/ossec/bin/wazuh-analysisd -t
RESULT=$?
echo "Exit code: $RESULT"
exit "$RESULT"
'
