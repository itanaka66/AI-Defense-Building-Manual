# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 2: The Breakage in local_rules.xml
# Section: 2.2 Where It Is Broken
# Run on: VM 220
# Script 2 of chapter 2 in this part

echo "===== VM220: WAZUH RULE XML VALIDATION DIAGNOSTIC ====="

python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path

base = Path("/var/ossec/etc/rules")
files = [
    base / "local_rules.xml",
    *sorted(base.glob("local_rules.xml.backup-*"))
]

for p in files:
    if not p.is_file():
        continue

    print(f"\nFILE={p.name}")
    try:
        ET.parse(p)
        print("XML_STATUS=VALID")
    except ET.ParseError as e:
        print("XML_STATUS=INVALID")
        print(f"ERROR_TYPE={type(e).__name__}")
        print(f"ERROR_POSITION_LINE={e.position[0]}")
        print(f"ERROR_POSITION_COLUMN={e.position[1]}")
        print(f"ERROR_MESSAGE={str(e).split(':')[0]}")
    except Exception as e:
        print(f"XML_STATUS=CHECK_ERROR TYPE={type(e).__name__}")
PY

echo
echo "--- 2. File metadata and hashes ---"
find /var/ossec/etc/rules -maxdepth 1 -type f \
  \( -name 'local_rules.xml' -o -name 'local_rules.xml.backup-*' \) \
  -exec stat -c '%A %a %U:%G %s %n' {} \; \
  -exec sha256sum {} \;

echo
echo "--- 3. Wazuh manager current health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "READ_ONLY_DIAGNOSTIC=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
