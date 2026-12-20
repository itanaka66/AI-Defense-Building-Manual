# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 1: What the Isolated Environment Needs
# Section: 1.3 Items Needed for a Minimal Configuration
# Run on: VM 220
# Script 4 of chapter 1 in this part

set -euo pipefail

echo "===== VM220: MINIMAL ISOLATED ANALYSISD CONFIG DISCOVERY ====="

echo
echo "--- 1. ossec.conf top-level elements (names only) ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse("/var/ossec/etc/ossec.conf").getroot()
for child in root:
    print(child.tag)
PY

echo
echo "--- 2. Relevant analysisd and ruleset element names ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse("/var/ossec/etc/ossec.conf").getroot()
for section in ("global", "alerts", "logging", "ruleset", "rule_test"):
    for node in root.findall(section):
        print(f"[{section}]")
        for child in node:
            print("  " + child.tag)
PY

echo
echo "--- 3. Existing analysisd-specific configuration names ---"
grep -nE '^[[:space:]]*<analysisd>|^[[:space:]]*</analysisd>|^[[:space:]]*<[a-zA-Z_][a-zA-Z0-9_-]*>' \
  /var/ossec/etc/ossec.conf | tail -100

echo
echo "--- 4. Isolated candidate remains unchanged ---"
sha256sum /var/ossec/etc/rules/local_rules.xml \
  /tmp/local_rules.xml.candidate-20261124

echo
echo "READ_ONLY_CONFIG_DISCOVERY=YES"
echo "NO_ISOLATION_FILES_CREATED=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
