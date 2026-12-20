# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.2 Making the Rejection Message Match the Limit
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the 413 rejection message follow the configured byte limit
# Changes: only the shadow's app/main.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/app/main.py")
source = path.read_text()

old = '''    async def _reject(self, send):
        body = b'{"detail":"Request body exceeds 256 KiB limit"}'
'''

new = '''    async def _reject(self, send):
        message = (
            f"Request body exceeds {self.max_body_bytes} byte limit"
        )
        body = (
            '{"detail":"' + message + '"}'
        ).encode("ascii")
'''

if source.count(old) != 1:
    raise SystemExit("Target code not found uniquely; no changes made")

path.write_text(source.replace(old, new, 1))
print("Shadow app/main.py updated")
PY
