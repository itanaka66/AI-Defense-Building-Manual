# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.2 Checking the Type of name
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the name type validation when issuing API tokens
# Changes: shadow app/services/api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old = '''    actor = _validate_actor(actor)
    principal_id = _validate_principal_id(principal_id)
    name = name.strip()
'''

new = '''    actor = _validate_actor(actor)
    principal_id = _validate_principal_id(principal_id)
    if not isinstance(name, str):
        raise ValueError("Token name must be a string")
    name = name.strip()
'''

if source.count(old) != 1:
    raise SystemExit("EXPECTED_SOURCE_NOT_FOUND_OR_AMBIGUOUS")

path.write_text(source.replace(old, new, 1))
print("TOKEN_NAME_TYPE_VALIDATION_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/services/api_tokens.py
