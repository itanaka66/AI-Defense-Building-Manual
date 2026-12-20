# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 3: Repairing the Configuration File
# Section: 3.2 Root Element, Owner and Permissions
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== XML ROOT TAG VERIFICATION ====="
python3 - <<'PY'
import re
import xml.etree.ElementTree as ET

p = "/var/ossec/etc/ossec.conf"
s = open(p, encoding="utf-8").read()

print("OPEN_TAG_COUNT =", len(re.findall(r"<ossec_config\s*>", s)))
print("CLOSE_TAG_COUNT =", len(re.findall(r"</ossec_config\s*>", s)))

root = ET.parse(p).getroot()
print("XML_ROOT =", root.tag)
print("LOCALFILE_COUNT =", len(root.findall("localfile")))
PY

echo
echo "===== FILE GROUP VERIFICATION ====="
getent group 110

echo
echo "===== WAZUH LOGCOLLECTOR OPTIONS ====="
/var/ossec/bin/wazuh-logcollector -h 2>&1 | head -45
