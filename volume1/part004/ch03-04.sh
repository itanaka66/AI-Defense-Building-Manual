# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 3: A Size Limit per Line
# Section: 3.2 Adding the Limit Constants
# Run on: security-core VM 220 (root)
# Script 4 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = "POLL_INTERVAL = 1.0\n"
new = """POLL_INTERVAL = 1.0
MAX_ALERT_LINE_BYTES = 1024 * 1024
READ_CHUNK_BYTES = 64 * 1024
"""

if source.count(old) != 1:
    raise SystemExit("ERROR: Expected constant not found exactly once")

path.write_text(source.replace(old, new, 1), encoding="utf-8")

print("Maximum alert line size: 1 MiB")
print("Read chunk size: 64 KiB")
PY

grep -nE '^(POLL_INTERVAL|MAX_ALERT_LINE_BYTES|READ_CHUNK_BYTES)' \
  /tmp/wazuh-collector-hardening-test.py
