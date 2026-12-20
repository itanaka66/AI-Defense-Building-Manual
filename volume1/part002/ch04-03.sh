# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 4: Monitoring Settings for the Wazuh Agent
# Section: 4.3 Validating the Settings
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 4 in this part

pct exec 109 -- bash -c '
echo "===== WAZUH CONFIG STRUCTURE VALIDATION ====="
python3 - <<'"'"'PY'"'"'
from pathlib import Path
import xml.etree.ElementTree as ET

content = Path("/var/ossec/etc/ossec.conf").read_text()
ET.fromstring("<config_root>\n" + content + "\n</config_root>")
print("PASS: all ossec_config blocks are well-formed")

root = ET.fromstring("<config_root>\n" + content + "\n</config_root>")
for localfile in root.findall(".//localfile"):
    location = localfile.findtext("location")
    if location == "/var/log/postgresql-wazuh/events.log":
        print("PASS: PostgreSQL JSON localfile configuration found")
        print("log_format:", localfile.findtext("log_format"))
        break
else:
    raise SystemExit("FAIL: PostgreSQL localfile configuration not found")
PY

echo
echo "===== WAZUH AGENT CONFIG TEST ====="
/var/ossec/bin/wazuh-agentd -t
RESULT=$?
echo "Exit code: $RESULT"
exit "$RESULT"
'
