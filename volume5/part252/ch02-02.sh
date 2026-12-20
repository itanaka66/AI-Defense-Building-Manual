# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 2: SSH Profiles for Claim Sending
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("app/services/firewall_claim_transport.py")
source = path.read_text()
updated = source

replacements = [
    (
        "def _send_claim_record(record):",
        "def _send_claim_record(record, *, ssh_config=None):",
    ),
    (
        "def send_pending_claims(*, limit=10, db_path=None):",
        "def send_pending_claims(*, limit=10, db_path=None, ssh_config=None):",
    ),
    (
        "def _lookup_claim_record(record):",
        "def _lookup_claim_record(record, *, ssh_config=None):",
    ),
    (
        "def reconcile_unknown_claims(*, limit=10, db_path=None):",
        "def reconcile_unknown_claims(*, limit=10, db_path=None, ssh_config=None):",
    ),
    (
        "def inspect_claim_record(record):",
        "def inspect_claim_record(record, *, ssh_config=None):",
    ),
    (
        "def inspect_claimed_without_evidence(*, limit=10, db_path=None):",
        "def inspect_claimed_without_evidence(*, limit=10, db_path=None, ssh_config=None):",
    ),
]
for old, new in replacements:
    assert updated.count(old) == 1, (old, updated.count(old))
    updated = updated.replace(old, new, 1)

old_ssh = "_ssh_arguments(),"
new_ssh = "_ssh_arguments() if ssh_config is None else _ssh_arguments_for_config(ssh_config),"
assert updated.count(old_ssh) == 3
updated = updated.replace(old_ssh, new_ssh)

old_timeout = "timeout=SSH_TIMEOUT_SECONDS,"
new_timeout = "timeout=SSH_TIMEOUT_SECONDS if ssh_config is None else ssh_config.timeout_seconds,"
assert updated.count(old_timeout) == 3
updated = updated.replace(old_timeout, new_timeout)

for old, new in [
    ("response_json = _send_claim_record(record)", "response_json = _send_claim_record(record) if ssh_config is None else _send_claim_record(record, ssh_config=ssh_config)"),
    ("response_json = _lookup_claim_record(record)", "response_json = _lookup_claim_record(record) if ssh_config is None else _lookup_claim_record(record, ssh_config=ssh_config)"),
    ("inspected = inspect_claim_record(record)", "inspected = inspect_claim_record(record) if ssh_config is None else inspect_claim_record(record, ssh_config=ssh_config)"),
]:
    assert updated.count(old) == 1, (old, updated.count(old))
    updated = updated.replace(old, new, 1)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-ssh-config-propagation")
assert not backup.exists()
backup.write_text(source)
temp = path.with_name(path.name + ".tmp")
temp.write_text(updated)
os.replace(temp, path)
ast.parse(path.read_text())
print("BACKUP_CREATED", backup.name)
print("SSH_CONFIG_PROPAGATION_ADDED")
print("AST_PARSE_PASS")
PY
