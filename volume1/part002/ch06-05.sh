# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.5 Validating the Rules
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 6 in this part

qm guest exec 220 -- bash -c '
echo "===== XML STRUCTURE CHECK ====="
python3 - <<'"'"'PY'"'"'
from pathlib import Path
import xml.etree.ElementTree as ET

p = Path("/var/ossec/etc/rules/local_rules.xml")
content = p.read_text()

ET.fromstring("<config_root>" + content + "</config_root>")
print("PASS: XML structure")

root = ET.fromstring("<config_root>" + content + "</config_root>")
rules = [
    r for r in root.iter("rule")
    if r.get("id") == "100106"
]

if len(rules) != 1:
    raise SystemExit("FAIL: Rule 100106 count is not 1")

r = rules[0]
print("Rule ID:", r.get("id"))
print("Level:", r.get("level"))
print("Frequency:", r.get("frequency"))
print("Timeframe:", r.get("timeframe"))
PY

echo
echo "===== WAZUH RULE VALIDATION ====="
/var/ossec/bin/wazuh-analysisd -t
'
