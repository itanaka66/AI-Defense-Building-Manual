# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 2: Fixing the Sending Process
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path

cli_path = Path("app/cli/firewall_claim_transport.py")
test_path = Path("tests/test_firewall_claim_transport_cli.py")

cli = cli_path.read_text(encoding="utf-8")
tests = test_path.read_text(encoding="utf-8")

old_calls = (
    "reconciliation = reconcile_unknown_claims(limit=args.limit)",
    "sending = send_pending_claims(limit=args.limit)",
)
new_calls = (
    "reconciliation = reconcile_unknown_claims(\n"
    "                    limit=args.limit, db_path=args.db_path\n"
    "                )",
    "sending = send_pending_claims(\n"
    "                        limit=args.limit, db_path=args.db_path\n"
    "                    )",
)
for old, new in zip(old_calls, new_calls):
    assert cli.count(old) == 1
    cli = cli.replace(old, new, 1)

old_reconcile = "def reconcile(*, limit):\n            order.append(\"reconcile\")"
new_reconcile = (
    "def reconcile(*, limit, db_path):\n"
    "            order.append(\"reconcile\")\n"
    "            assert limit == 3\n"
    "            assert db_path == self.db"
)
assert tests.count(old_reconcile) == 1
tests = tests.replace(old_reconcile, new_reconcile, 1)

old_send = "def send(*, limit):\n            order.append(\"send\")"
new_send = (
    "def send(*, limit, db_path):\n"
    "            order.append(\"send\")\n"
    "            assert limit == 3\n"
    "            assert db_path == self.db"
)
assert tests.count(old_send) == 1
tests = tests.replace(old_send, new_send, 1)

ast.parse(cli)
ast.parse(tests)

changes = ((cli_path, cli), (test_path, tests))
backups = []
temporaries = []
for path, updated in changes:
    backup = path.with_name(path.name + ".bak-dbpath-cli")
    temporary = path.with_name(path.name + ".tmp-dbpath-cli")
    assert not backup.exists()
    assert not temporary.exists()
    backups.append((path, backup))
    temporaries.append((path, temporary, updated))

for path, backup in backups:
    backup.write_text(path.read_text(encoding="utf-8"), encoding="utf-8")

try:
    for path, temporary, updated in temporaries:
        with temporary.open("x", encoding="utf-8") as stream:
            stream.write(updated)
            stream.flush()
            os.fsync(stream.fileno())
    for path, temporary, updated in temporaries:
        os.replace(temporary, path)
except Exception:
    for path, temporary, updated in temporaries:
        temporary.unlink(missing_ok=True)
    raise

print("CLI_DB_PATH_FORWARDING_PASS")
print("CLI_TEST_DB_PATH_ASSERTIONS_ADDED")
print("AST_PARSE_PASS")
for path, backup in backups:
    print(f"BACKUP={backup}")
PY
