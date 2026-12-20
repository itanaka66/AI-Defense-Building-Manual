# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 2: Issuing, Listing and the CLI
# Section: 2.2 Listing
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/api_tokens.py only
# Purpose: add principal_id to the token list
# Changes: 1 shadow source file. No DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old_select = '''            SELECT token_id, name, scopes, created_at,
                   expires_at, revoked_at, last_used_at
            FROM api_tokens
'''
new_select = '''            SELECT token_id, name, scopes, created_at,
                   expires_at, revoked_at, last_used_at, principal_id
            FROM api_tokens
'''

if source.count(old_select) != 1:
    raise SystemExit("LIST_TOKEN_SELECT_NOT_UNIQUE")
source = source.replace(old_select, new_select, 1)

old_result = '''            "last_used_at": row["last_used_at"],
        })
'''
new_result = '''            "last_used_at": row["last_used_at"],
            "principal_id": row["principal_id"],
        })
'''

if source.count(old_result) != 1:
    raise SystemExit("LIST_TOKEN_RESULT_NOT_UNIQUE")
source = source.replace(old_result, new_result, 1)

path.write_text(source)
print("LIST_TOKENS_PRINCIPAL_ID_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/api_tokens.py

echo "SYNTAX_CHECK=PASS"
