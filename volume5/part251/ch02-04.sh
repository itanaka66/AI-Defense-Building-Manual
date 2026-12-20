# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("tests/test_firewall_authorization_transport_cli.py")
source = path.read_text()
anchor = '''    def test_success_returns_zero(self):
        code, result = self.run_cli()
        self.assertEqual(code, 0)
        self.assertEqual(result["status"], "ok")
'''
addition = anchor + '''
    def test_worker_receives_explicit_database_path_and_limit(self):
        output = StringIO()
        expected = {"selected": 0, "claimed": 0, "registered": 0, "expired": 0, "unknown": 0, "failed": 0}
        with patch.object(cli, "LOCK_PATH", self.lock), patch.object(
            cli, "send_pending_authorizations", return_value=expected
        ) as worker, patch(
            "sys.argv",
            ["authorization-cli", "--db-path", str(self.db), "--limit", "3"],
        ), redirect_stdout(output):
            code = cli.main()

        self.assertEqual(code, 0)
        worker.assert_called_once_with(limit=3, db_path=self.db)
'''
if source.count(anchor) != 1:
    raise SystemExit(f"ABORT: expected exactly one test anchor, found {source.count(anchor)}")
updated = source.replace(anchor, addition)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-db-path")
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
print("CLI_DB_PATH_TEST_ADDED")
print("AST_PARSE_PASS")
PY
