# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 2: SSH Profiles for Claim Sending
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("app/cli/firewall_claim_transport.py")
source = path.read_text()
updated = source

old = '''from app.services.firewall_claim_transport import (
    reconcile_unknown_claims,
    send_pending_claims,
)
'''
new = '''from app.services.firewall_claim_transport import (
    TEST_SSH_CONFIG,
    reconcile_unknown_claims,
    send_pending_claims,
)
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''    parser.add_argument("--limit", type=int, default=1)
    args = parser.parse_args(argv)
'''
new = '''    parser.add_argument("--limit", type=int, default=1)
    parser.add_argument(
        "--ssh-profile",
        choices=("production", "test"),
        default="production",
    )
    args = parser.parse_args(argv)
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''    try:
        with LOCK_PATH.open("a", encoding="ascii") as lock_file:
'''
new = '''    ssh_options = (
        {}
        if args.ssh_profile == "production"
        else {"ssh_config": TEST_SSH_CONFIG}
    )
    try:
        with LOCK_PATH.open("a", encoding="ascii") as lock_file:
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''                reconciliation = reconcile_unknown_claims(
                    limit=args.limit, db_path=args.db_path
                )
'''
new = '''                reconciliation = reconcile_unknown_claims(
                    limit=args.limit, db_path=args.db_path, **ssh_options
                )
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''                    sending = send_pending_claims(
                        limit=args.limit, db_path=args.db_path
                    )
'''
new = '''                    sending = send_pending_claims(
                        limit=args.limit, db_path=args.db_path, **ssh_options
                    )
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-ssh-profile")
assert not backup.exists()
backup.write_text(source)
temp = path.with_name(path.name + ".tmp")
temp.write_text(updated)
os.replace(temp, path)
ast.parse(path.read_text())
print("BACKUP_CREATED", backup.name)
print("CLI_SSH_PROFILE_ADDED")
print("DEFAULT_PROFILE_PRODUCTION")
print("AST_PARSE_PASS")
PY
