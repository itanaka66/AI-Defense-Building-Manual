# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 3: Adding the Three Fields
# Section: 3.1 Fixing the Relay
# Run on: VM 220
# Script 1 of chapter 3 in this part

set -euo pipefail
cd /opt/ai-defense-relay

python3 - <<'PY'
from pathlib import Path
import hashlib
import ipaddress

path = Path("/opt/ai-defense-relay/relay.py")
source = path.read_text(encoding="utf-8")

old_import = "import re\n"
new_import = "import ipaddress\nimport re\n"

old_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)'''

new_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
    "agent.name",
    "data.srcip",
    "data.dstip",
)'''

old_decoder = '''        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value
'''

new_decoder = '''        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value

        elif field == "agent.name":
            if not isinstance(value, str) or not value or len(value) > 128:
                return None
            result[field] = value

        elif field in ("data.srcip", "data.dstip"):
            if not isinstance(value, str):
                return None
            try:
                result[field] = str(ipaddress.ip_address(value))
            except ValueError:
                return None
'''

for label, old in (
    ("import", old_import),
    ("allowlist", old_fields),
    ("decoder branch", old_decoder),
):
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: expected one {label} match, found {count}")

updated = source.replace(old_import, new_import, 1)
updated = updated.replace(old_fields, new_fields, 1)
updated = updated.replace(old_decoder, new_decoder, 1)

compile(updated, str(path), "exec")
path.write_text(updated, encoding="utf-8")

print("RELAY_SOURCE_UPDATED=YES")
print("PYTHON_COMPILE=PASS")
print("NEW_FIELDS=agent.name,data.srcip,data.dstip")
print("FILE_SHA256=" + hashlib.sha256(path.read_bytes()).hexdigest())
PY

echo
echo "===== RELAY CHANGE VERIFICATION ====="
grep -n -A12 'ALLOWED_FIELDS = (' relay.py
grep -n -A24 'elif field == "decoder.name"' relay.py
echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-relay.service
