# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 3: A Size Limit per Line
# Section: 3.4 Fixing the Newline Check
# Run on: security-core VM 220 (root)
# Script 7 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = r'b"\\n"'
new = r'b"\n"'

count = source.count(old)

if count != 3:
    raise SystemExit(
        f"ERROR: Expected 3 escaped newline checks, found {count}"
    )

source = source.replace(old, new)
path.write_text(source, encoding="utf-8")

print("Corrected newline checks:", count)
PY

sed -n '355,390p' /tmp/wazuh-collector-hardening-test.py

python3 -m py_compile /tmp/wazuh-collector-hardening-test.py \
  && echo "Python syntax: PASS"
