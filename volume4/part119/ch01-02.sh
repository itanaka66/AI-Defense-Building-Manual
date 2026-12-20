# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 1: Tests for the Token CLI
# Section: 1.2 Fixing the List Display Bug
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the duplicate-argument bug in the shadow CLI list display
# Changes: yes (only the shadow's app/cli/api_tokens.py)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

old = '''            for item in list_tokens():
                print(
                    "TOKEN_ID={token_id} NAME={name!r} "
                    "SCOPES={scopes} CREATED={created_at} "
                    "EXPIRES={expires_at} REVOKED={revoked_at} "
                    "LAST_USED={last_used_at} PRINCIPAL_ID={principal_id}".format(
                        principal_id=item["principal_id"] or "UNASSIGNED",
                        **item,
                    )
                )
'''

new = '''            for item in list_tokens():
                display_item = dict(item)
                display_item["principal_id"] = (
                    display_item["principal_id"] or "UNASSIGNED"
                )
                print(
                    "TOKEN_ID={token_id} NAME={name!r} "
                    "SCOPES={scopes} CREATED={created_at} "
                    "EXPIRES={expires_at} REVOKED={revoked_at} "
                    "LAST_USED={last_used_at} PRINCIPAL_ID={principal_id}".format(
                        **display_item,
                    )
                )
'''

if old not in source:
    raise SystemExit("TARGET_BLOCK_NOT_FOUND")

path.write_text(source.replace(old, new, 1))
print("CLI_LIST_FORMAT_FIXED")
PY
