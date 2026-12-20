# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 2: The Breakage in local_rules.xml
# Section: 2.1 Local Rules and Decoders
# Run on: VM 220
# Script 1 of chapter 2 in this part

echo "===== VM220: WAZUH CUSTOM RULE AND DECODER INVENTORY ====="

echo
echo "--- 1. Existing custom rule IDs and groups ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path

p = Path("/var/ossec/etc/rules/local_rules.xml")
if not p.is_file():
    print("LOCAL_RULES_NOT_FOUND")
else:
    try:
        root = ET.parse(p).getroot()
        for rule in root.iter("rule"):
            rid = rule.get("id", "")
            level = rule.get("level", "")
            description = rule.findtext("description", default="")
            groups = [
                (g.text or "").strip()
                for g in rule.findall("group")
            ]
            print(
                f"RULE_ID={rid} LEVEL={level} "
                f"GROUPS={','.join(groups)} "
                f"DESCRIPTION={description[:120]}"
            )
    except Exception as e:
        print(f"RULE_XML_PARSE_ERROR={type(e).__name__}")

print("\n--- 2. Existing decoder names ---")
p = Path("/var/ossec/etc/decoders/")

for f in sorted(p.glob("*.xml")):
    try:
        root = ET.parse(f).getroot()
        for decoder in root.iter("decoder"):
            name = decoder.get("name", "")
            if name:
                print(f"DECODER={name} FILE={f.name}")
    except Exception as e:
        print(f"DECODER_PARSE_ERROR FILE={f.name} TYPE={type(e).__name__}")

print("\n--- 3. Custom integration executable names ---")
p = Path("/var/ossec/integrations")
if p.is_dir():
    for f in sorted(p.iterdir()):
        if f.is_file():
            print(f"INTEGRATION_FILE={f.name}")
PY

echo
echo "--- 4. Wazuh manager service health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "READ_ONLY_INVENTORY=YES"
echo "WAZUH_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
