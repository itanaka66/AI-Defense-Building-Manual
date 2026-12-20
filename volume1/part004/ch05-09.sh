# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.4 Reporting EOF While Skipping
# Run on: security-core VM 220 (root)
# Script 9 of chapter 5 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''        if not chunk:
            return "discarding", None, True
'''

new = '''        if not chunk:
            return "eof", None, False
'''

if source.count(old) != 1:
    raise SystemExit(
        f"Expected exactly one match, found {source.count(old)}"
    )

path.write_text(source.replace(old, new), encoding="utf-8")
print("EOF detection during discard updated")
PY
