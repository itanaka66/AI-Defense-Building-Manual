# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 1: The Command
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && set -eu && cat > /tmp/test_firewall_inspect_worker_cli.py.new <<'PY'
import json
import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest.mock import patch

from app.cli import firewall_inspect_worker as cli


class TestFirewallInspectWorkerCLI(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.db = self.root / "test.db"
        self.db.touch()
        self.lock = self.root / "worker.lock"

    def run_cli(self, result=None, error=False, profile="production"):
        output = StringIO()
        expected_options = (
            {}
            if profile == "production"
            else {
                "ssh_config": cli.TEST_SSH_CONFIG,
                "verifier_config": cli.TEST_VERIFIER_CONFIG,
            }
        )

        def worker(*, limit, db_path, **kwargs):
            self.assertEqual(limit, 3)
            self.assertEqual(db_path, self.db)
            self.assertEqual(kwargs, expected_options)
            if error:
                raise RuntimeError("worker failed")
            return result or {
                "selected": 0,
                "attempted": 0,
                "succeeded": 0,
                "failed": 0,
                "expired": 0,
                "blocked": 0,
                "unknown": 0,
            }

        with (
            patch.object(cli, "LOCK_PATH", self.lock),
            patch.object(
                cli,
                "inspect_claimed_without_evidence",
                side_effect=worker,
            ),
            redirect_stdout(output),
        ):
            arguments = [
                "--db-path", str(self.db),
                "--limit", "3",
            ]
            if profile != "production":
                arguments.extend(["--ssh-profile", profile])
            code = cli.main(arguments)

        return code, json.loads(output.getvalue())

    def test_production_profile_uses_production_defaults(self):
        code, output = self.run_cli()
        self.assertEqual(code, 0)
        self.assertEqual(output["status"], "ok")

    def test_test_profile_passes_test_ssh_and_verifier_configs(self):
        code, output = self.run_cli(profile="test")
        self.assertEqual(code, 0)
        self.assertEqual(output["status"], "ok")

    def test_worker_failure_returns_nonzero(self):
        code, output = self.run_cli(error=True)
        self.assertEqual(code, 2)
        self.assertEqual(output["status"], "partial_failure")
        self.assertEqual(output["worker"]["status"], "worker_error")

    def test_failed_expired_blocked_and_unknown_fail_closed(self):
        for field in ("failed", "expired", "blocked", "unknown"):
            with self.subTest(field=field):
                result = {
                    "selected": 1,
                    "attempted": 1,
                    "succeeded": 0,
                    "failed": 0,
                    "expired": 0,
                    "blocked": 0,
                    "unknown": 0,
                }
                result[field] = 1
                code, output = self.run_cli(result=result)
                self.assertEqual(code, 2)
                self.assertEqual(output["status"], "partial_failure")

    def test_lock_contention_skips_worker(self):
        output = StringIO()
        with (
            patch.object(cli, "LOCK_PATH", self.lock),
            patch.object(
                cli.fcntl,
                "flock",
                side_effect=BlockingIOError,
            ),
            patch.object(cli, "inspect_claimed_without_evidence") as worker,
            redirect_stdout(output),
        ):
            code = cli.main(["--db-path", str(self.db)])

        self.assertEqual(code, 0)
        self.assertEqual(
            json.loads(output.getvalue()),
            {"status": "already_running"},
        )
        worker.assert_not_called()

    def test_missing_database_is_rejected(self):
        with self.assertRaises(SystemExit) as raised:
            cli.main(["--db-path", str(self.root / "missing.db")])
        self.assertEqual(raised.exception.code, 2)

    def test_invalid_limit_is_rejected(self):
        with self.assertRaises(SystemExit) as raised:
            cli.main([
                "--db-path", str(self.db),
                "--limit", "101",
            ])
        self.assertEqual(raised.exception.code, 2)


if __name__ == "__main__":
    unittest.main()
PY
./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path

source = Path("/tmp/test_firewall_inspect_worker_cli.py.new")
ast.parse(source.read_text(encoding="utf-8"))
target = Path("tests/test_firewall_inspect_worker_cli.py")
if target.exists():
    raise SystemExit("REFUSING_TO_OVERWRITE_EXISTING_TEST")
os.replace(source, target)
print("INSPECT_WORKER_CLI_TEST_CREATED")
print("AST_PARSE_PASS")
PY
