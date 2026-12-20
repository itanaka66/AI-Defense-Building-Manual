# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 3: Tests for Invalid Principal ID Values
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: change the test data to real control characters
# Changes: only the shadow's test file

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

source = source.replace(
    '"operator\\\\\\\\n01",',
    '"operator\\\\n01",',
)
source = source.replace(
    '"operator\\\\\\\\t01",',
    '"operator\\\\t01",',
)
source = source.replace(
    '"operator\\\\\\\\x0001",',
    '"operator\\\\x0001",',
)

path.write_text(source)
print("CONTROL_CHARACTER_CASES_FIXED")
PY

sed -n '112,121p' tests/test_api_tokens.py
