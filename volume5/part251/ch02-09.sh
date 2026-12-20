# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 9 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
anchor = '''    def test_reconcile_authorized_registers_and_enqueues_claim(self):
'''
addition = '''    def test_reconcile_explicit_db_path_never_uses_default_database_connection(self):
        self._set_authorization_unknown()
        with patch.object(
            transport, "_connection",
            side_effect=AssertionError("default production DB connection used"),
        ), patch.object(
            transport, "_lookup_record",
            return_value=self._lookup_response(),
        ) as lookup, patch.object(
            transport.time, "time", return_value=1790000000
        ):
            result = transport.reconcile_unknown_authorizations(
                limit=1, db_path=self.db_path
            )

        self.assertEqual(
            result,
            {"selected": 1, "registered": 1, "expired": 0,
             "unknown": 0, "failed": 0},
        )
        lookup.assert_called_once()
        record = self.read_record()
        self.assertEqual(record["status"], "registered")
        self.assertIsNotNone(record["registered_at"])
        claims = self.read_claims()
        self.assertEqual(len(claims), 1)
        self.assertEqual(claims[0]["status"], "pending")
        self.assertEqual(claims[0]["request_digest"], DIGEST)

'''
if source.count(anchor) != 1:
    raise SystemExit(f"ABORT: expected exactly one insertion anchor, found {source.count(anchor)}")
updated = source.replace(anchor, addition + anchor)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-reconcile-db-path")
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
print("RECONCILE_DB_ISOLATION_TEST_ADDED")
print("AST_PARSE_PASS")
PY
