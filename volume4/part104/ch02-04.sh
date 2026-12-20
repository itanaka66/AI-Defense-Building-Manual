# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 2: Issuing, Listing and the CLI
# Section: 2.3 The CLI
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/cli/api_tokens.py only
# Purpose: make the principal ID required in the CLI and show it in the list too
# Changes: 1 shadow source file. No DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/cli/api_tokens.py \
  app/cli/api_tokens.py.pre-principal-id

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

old_arg = '''    issue.add_argument("--name", required=True)
    issue.add_argument(
        "--scopes",
'''
new_arg = '''    issue.add_argument("--name", required=True)
    issue.add_argument(
        "--principal-id",
        required=True,
        help="Stable operator/service principal identifier",
    )
    issue.add_argument(
        "--scopes",
'''

if source.count(old_arg) != 1:
    raise SystemExit("CLI_ISSUE_ARGUMENT_BLOCK_NOT_UNIQUE")
source = source.replace(old_arg, new_arg, 1)

old_call = '''                args.expires_in_days,
                actor=actor,
            )
'''
new_call = '''                args.expires_in_days,
                actor=actor,
                principal_id=args.principal_id,
            )
'''

if source.count(old_call) != 1:
    raise SystemExit("CLI_ISSUE_CALL_NOT_UNIQUE")
source = source.replace(old_call, new_call, 1)

old_display = '''                    "EXPIRES={expires_at} REVOKED={revoked_at} "
                    "LAST_USED={last_used_at}".format(**item)
'''
new_display = '''                    "EXPIRES={expires_at} REVOKED={revoked_at} "
                    "LAST_USED={last_used_at} PRINCIPAL_ID={principal_id}".format(
                        principal_id=item["principal_id"] or "UNASSIGNED",
                        **item,
                    )
'''

if source.count(old_display) != 1:
    raise SystemExit("CLI_LIST_DISPLAY_NOT_UNIQUE")
source = source.replace(old_display, new_display, 1)

path.write_text(source)
print("TOKEN_CLI_PRINCIPAL_ID_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/cli/api_tokens.py

echo "SYNTAX_CHECK=PASS"
