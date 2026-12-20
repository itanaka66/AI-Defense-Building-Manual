# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
anchor = '''    def test_success_registers_outbox_record(self, run, connection):
'''
addition = '''    def test_explicit_db_path_never_uses_default_database_connection(self):
        with patch.object(
            transport, "_connection",
            side_effect=AssertionError("default production DB connection used"),
        ), patch.object(
            transport, "_send_record",
            side_effect=transport.FirewallAuthorizationTransportError("isolated test"),
        ) as send:
            result = transport.send_pending_authorizations(
                limit=1, db_path=self.db_path
            )

        self.assertEqual(
            result,
            {"selected": 1, "claimed": 1, "registered": 0,
             "expired": 0, "unknown": 1, "failed": 1},
        )
        send.assert_called_once()
        record = self.read_record()
        self.assertEqual(record["status"], "unknown")
        self.assertEqual(record["token"], TOKEN)
        self.assertEqual(self.read_claims(), [])

'''
if source.count(anchor) != 1:
    raise SystemExit(f"ABORT: expected exactly one insertion anchor, found {source.count(anchor)}")
updated = source.replace(anchor, addition + anchor)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-explicit-db-path")
if backup.exists():
    raise SystemExit(f"ABORT: backup already exists: {backup}")
backup.write_text(source)
os.chmod(backup, path.stat().st_mode)

temporary = path.with_name(path.name + ".tmp")
temporary.write_text(updated)
os.chmod(temporary, path.stat().st_mode)
os.replace(temporary, path)

ast.parse(path.read_text())
print("BACKUP_CREATED", backup)
print("EXPLICIT_DB_ISOLATION_TEST_ADDED")
print("AST_PARSE_PASS")
PY
