# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 2: Issuing, Listing and the CLI
# Section: 2.1 Issuing
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/api_tokens.py only
# Purpose: support principal_id when issuing tokens
# Changes: 1 shadow source file. No changes to the shadow DB

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old = '''def issue_token(
    name: str,
    scopes: set[str],
    expires_in_days: int,
    actor: str = "system",
):
    actor = _validate_actor(actor)
'''

new = '''def _validate_principal_id(principal_id: str | None) -> str | None:
    if principal_id is None:
        return None
    if (
        not isinstance(principal_id, str)
        or not principal_id
        or len(principal_id) > 128
        or principal_id.strip() != principal_id
        or any(ord(ch) < 32 or ord(ch) == 127 for ch in principal_id)
    ):
        raise ValueError("Invalid principal ID")
    return principal_id


def issue_token(
    name: str,
    scopes: set[str],
    expires_in_days: int,
    actor: str = "system",
    principal_id: str | None = None,
):
    actor = _validate_actor(actor)
    principal_id = _validate_principal_id(principal_id)
'''

if source.count(old) != 1:
    raise SystemExit("ISSUE_TOKEN_SIGNATURE_NOT_UNIQUE")

source = source.replace(old, new, 1)

old_insert = '''            INSERT INTO api_tokens (
                token_id, secret_hash, name, scopes,
                created_at, expires_at
            ) VALUES (?, ?, ?, ?, ?, ?)
'''
new_insert = '''            INSERT INTO api_tokens (
                token_id, secret_hash, name, scopes,
                created_at, expires_at, principal_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
'''

if source.count(old_insert) != 1:
    raise SystemExit("TOKEN_INSERT_NOT_UNIQUE")

source = source.replace(old_insert, new_insert, 1)

old_values = '''                created_at,
                expires_at,
            ),
'''
new_values = '''                created_at,
                expires_at,
                principal_id,
            ),
'''

if source.count(old_values) != 1:
    raise SystemExit("TOKEN_INSERT_VALUES_NOT_UNIQUE")

source = source.replace(old_values, new_values, 1)

path.write_text(source)
print("TOKEN_SERVICE_PRINCIPAL_ID_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/api_tokens.py

echo "SYNTAX_CHECK=PASS"
