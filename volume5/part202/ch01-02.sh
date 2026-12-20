# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 202 — Chapter 1: Failure Judgment in the Authorization Command
# Section: 1.1 Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c '
import ast
from pathlib import Path

p = Path("tests/test_firewall_authorization_transport_cli.py")
s = p.read_text()
replacements = [
    ("with patch.object(cli, \"LOCK_PATH\", self.lock), patch.object(cli, \"send_pending_authorizations\", return_value=counts), redirect_stdout(output):\n            code = cli.main([\"--db-path\", str(self.db), \"--limit\", \"1\"])",
     "with patch.object(cli, \"LOCK_PATH\", self.lock), patch.object(cli, \"send_pending_authorizations\", return_value=counts), patch(\"sys.argv\", [\"authorization-cli\", \"--db-path\", str(self.db), \"--limit\", \"1\"]), redirect_stdout(output):\n            code = cli.main()"),
    ("with patch.object(cli, \"LOCK_PATH\", self.lock), patch.object(cli.fcntl, \"flock\", side_effect=BlockingIOError), patch.object(cli, \"send_pending_authorizations\") as worker, redirect_stdout(output):\n            code = cli.main([\"--db-path\", str(self.db)])",
     "with patch.object(cli, \"LOCK_PATH\", self.lock), patch.object(cli.fcntl, \"flock\", side_effect=BlockingIOError), patch.object(cli, \"send_pending_authorizations\") as worker, patch(\"sys.argv\", [\"authorization-cli\", \"--db-path\", str(self.db)]), redirect_stdout(output):\n            code = cli.main()"),
    ("with self.assertRaises(SystemExit) as raised:\n            cli.main([\"--db-path\", str(self.root / \"missing.db\")])",
     "with patch(\"sys.argv\", [\"authorization-cli\", \"--db-path\", str(self.root / \"missing.db\")]), self.assertRaises(SystemExit) as raised:\n            cli.main()"),
    ("with self.assertRaises(SystemExit) as raised:\n            cli.main([\"--db-path\", str(self.db), \"--limit\", \"101\"])",
     "with patch(\"sys.argv\", [\"authorization-cli\", \"--db-path\", str(self.db), \"--limit\", \"101\"]), self.assertRaises(SystemExit) as raised:\n            cli.main()"),
]
for old, new in replacements:
    if s.count(old) != 1:
        raise SystemExit("ABORT: expected exactly one match: " + old[:70])
    s = s.replace(old, new)
if "import sys" in s:
    raise SystemExit("ABORT: unexpected sys import")
backup = Path("backups/authorization-cli-fail-closed-20261216/test_firewall_authorization_transport_cli.py.pre-argv-fix")
if backup.exists():
    raise SystemExit("ABORT: test backup already exists")
backup.write_text(p.read_text())
ast.parse(s)
p.write_text(s)
ast.parse(p.read_text())
print("TEST_PATCH: PASS")
print("BACKUP:", backup)
print("AST_VALIDATION: PASS")
'
