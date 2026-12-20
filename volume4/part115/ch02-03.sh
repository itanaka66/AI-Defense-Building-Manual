# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 2: The Execution Gateway
# Section: 2.2 Tests of the Type Check
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the common validation function accessible from the tests
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_execution_gateway.py")
text = p.read_text()

old = "    resolve_execution_recovery,\n"
new = "    resolve_execution_recovery,\n    _validate_action,\n"

assert text.count(old) == 1
p.write_text(text.replace(old, new, 1))
print("VALIDATOR_TEST_IMPORT_ADDED")
PY
