# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 1: Cancellation
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: remove the call to the nonexistent add_proposal()
# Changes: shadow test code only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
text = path.read_text()

start = text.index("class TestExecutionCancellation")
end = text.find("\n\nclass ", start + 1)
if end < 0:
    end = len(text)

section = text[start:end]
target = "        self.add_proposal()\n"

if section.count(target) != 2:
    raise SystemExit(
        f"EXPECTED_TWO_CALLS_FOUND_{section.count(target)}"
    )

section = section.replace(target, "", 2)
path.write_text(text[:start] + section + text[end:])
print("CANCEL_TEST_SETUP_FIXED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_gateway.py
