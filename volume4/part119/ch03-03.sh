# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 3: Tests for Invalid Principal ID Values
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: change to test data containing control characters and check the content
# Changes: only the shadow's test file

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

source = source.replace(r'"operator\\n01",', r'"operator\n01",')
source = source.replace(r'"operator\\t01",', r'"operator\t01",')
source = source.replace(r'"operator\\x0001",', r'"operator\x0001",')

path.write_text(source)

for line in source.splitlines():
    if any(x in line for x in ("operator",)):
        if "\\n01" in line or "\\t01" in line or "\\x0001" in line:
            print("SOURCE:", repr(line))
PY
