# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 2: SSH Profiles for Claim Sending
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("tests/test_firewall_claim_transport_cli.py")
source = path.read_text()
updated = source

old = "    def run_cli(self, reconciliation=None, sending=None, reconcile_error=False, send_error=False):"
new = "    def run_cli(self, reconciliation=None, sending=None, reconcile_error=False, send_error=False, ssh_profile='production'):"
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''        def reconcile(*, limit, db_path):
            order.append("reconcile")
            assert limit == 3
            assert db_path == self.db
'''
new = '''        def reconcile(*, limit, db_path, ssh_config=None):
            order.append("reconcile")
            assert limit == 3
            assert db_path == self.db
            expected_config = cli.TEST_SSH_CONFIG if ssh_profile == "test" else None
            assert ssh_config is expected_config
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''        def send(*, limit, db_path):
            order.append("send")
            assert limit == 3
            assert db_path == self.db
'''
new = '''        def send(*, limit, db_path, ssh_config=None):
            order.append("send")
            assert limit == 3
            assert db_path == self.db
            expected_config = cli.TEST_SSH_CONFIG if ssh_profile == "test" else None
            assert ssh_config is expected_config
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = '''            code = cli.main(["--db-path", str(self.db), "--limit", "3"])
'''
new = '''            arguments = ["--db-path", str(self.db), "--limit", "3"]
            if ssh_profile != "production":
                arguments.extend(["--ssh-profile", ssh_profile])
            code = cli.main(arguments)
'''
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

marker = '''    def test_reconciles_before_sending_and_returns_success(self):
'''
addition = '''    def test_test_profile_is_passed_to_both_workers(self):
        code, result, order = self.run_cli(ssh_profile="test")
        self.assertEqual(code, 0)
        self.assertEqual(order, ["reconcile", "send"])
        self.assertEqual(result["status"], "ok")

'''
assert updated.count(marker) == 1
updated = updated.replace(marker, addition + marker, 1)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-ssh-profile-tests")
assert not backup.exists()
backup.write_text(source)
temp = path.with_name(path.name + ".tmp")
temp.write_text(updated)
os.replace(temp, path)
ast.parse(path.read_text())
print("BACKUP_CREATED", backup.name)
print("CLI_PROFILE_TEST_ADDED")
print("DEFAULT_PRODUCTION_ARGUMENTS_PRESERVED")
print("AST_PARSE_PASS")
PY
