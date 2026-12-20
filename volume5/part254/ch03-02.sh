# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 3: The Command
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_cli.py")
source = path.read_text()

old = '''    def test_worker_receives_explicit_database_path_and_limit(self):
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
assert source.count(old) == 1

new = old + '''
    def test_test_ssh_profile_passes_isolated_transport_configs(self):
        output = StringIO()
        expected = {
            "selected": 0, "claimed": 0, "registered": 0,
            "expired": 0, "unknown": 0, "failed": 0,
        }
        with patch.object(cli, "LOCK_PATH", self.lock), patch.object(
            cli, "send_pending_authorizations", return_value=expected
        ) as worker, redirect_stdout(output):
            code = cli.main([
                "--db-path", str(self.db),
                "--limit", "2",
                "--ssh-profile", "test",
            ])

        self.assertEqual(code, 0)
        worker.assert_called_once_with(
            limit=2,
            db_path=self.db,
            ssh_config=cli.TEST_SSH_CONFIG,
            verifier_config=cli.TEST_VERIFIER_CONFIG,
        )

    def test_production_ssh_profile_is_default(self):
        output = StringIO()
        expected = {
            "selected": 0, "claimed": 0, "registered": 0,
            "expired": 0, "unknown": 0, "failed": 0,
        }
        with patch.object(cli, "LOCK_PATH", self.lock), patch.object(
            cli, "send_pending_authorizations", return_value=expected
        ) as worker, redirect_stdout(output):
            code = cli.main(["--db-path", str(self.db)])

        self.assertEqual(code, 0)
        worker.assert_called_once_with(limit=10, db_path=self.db)
'''
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-ssh-profile")
assert not backup.exists(), f"backup already exists: {backup}"
backup.write_text(path.read_text())
print("BACKUP_CREATED", backup)

with tempfile.NamedTemporaryFile(
    mode="w", encoding="utf-8", dir=path.parent, delete=False
) as handle:
    handle.write(source)
    temporary = Path(handle.name)

temporary.replace(path)
print("TEST_PROFILE_ASSERTIONS_ADDED")
print("PRODUCTION_DEFAULT_ASSERTION_ADDED")
print("AST_PARSE_PASS")
PY
