# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.1 A Function to Check Principal IDs
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: add an input validation function for the authenticated executor principal ID
# Changes: shadow source only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

anchor = "\ndef _validate_action(row: sqlite3.Row) -> None:\n"

if "_validate_executor_principal" in text:
    raise SystemExit("VALIDATOR_ALREADY_EXISTS")

if text.count(anchor) != 1:
    raise SystemExit("INSERTION_ANCHOR_NOT_UNIQUE")

addition = '''

def _validate_executor_principal(principal_id: str) -> str:
    """Validate an authenticated executor principal identifier."""
    if (
        not isinstance(principal_id, str)
        or not principal_id
        or principal_id != principal_id.strip()
        or len(principal_id) > 128
        or any(ord(char) < 32 or ord(char) == 127 for char in principal_id)
    ):
        raise ExecutionIntegrityError("Invalid executor principal identity")
    return principal_id

'''

path.write_text(text.replace(anchor, addition + anchor, 1))
print("EXECUTOR_PRINCIPAL_VALIDATOR_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestAuthenticatedExecutorPrincipal \
  -v
