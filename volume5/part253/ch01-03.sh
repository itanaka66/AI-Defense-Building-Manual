# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 1: Passing to the Main Code
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("app/services/firewall_claim_transport.py")
source = path.read_text()
original = source

def replace_once(old, new, label):
    global source
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT {label}: expected 1 occurrence, found {count}")
    source = source.replace(old, new, 1)

replace_once(
    "def inspect_claim_record(record, *, ssh_config=None):",
    "def inspect_claim_record(record, *, ssh_config=None, verifier_config=None):",
    "inspect signature",
)
replace_once(
    "            claim_id=claim_id,\n            nonce=nonce,\n        )",
    "            claim_id=claim_id,\n            nonce=nonce,\n            verifier_config=verifier_config,\n        )",
    "inspect verifier forwarding",
)
replace_once(
    "def inspect_claimed_without_evidence(*, limit=10, db_path=None, ssh_config=None):",
    "def inspect_claimed_without_evidence(*, limit=10, db_path=None, ssh_config=None, verifier_config=None):",
    "worker signature",
)
replace_once(
    "            inspected = inspect_claim_record(record) if ssh_config is None else inspect_claim_record(record, ssh_config=ssh_config)",
    "            inspected = inspect_claim_record(\n                record,\n                ssh_config=ssh_config,\n                verifier_config=verifier_config,\n            )",
    "worker inspect call",
)
replace_once(
    "                    nonce=inspected[\"nonce\"],\n                    raw_response=inspected[\"raw_response\"],\n                )",
    "                    nonce=inspected[\"nonce\"],\n                    raw_response=inspected[\"raw_response\"],\n                    verifier_config=verifier_config,\n                )",
    "worker store forwarding",
)

ast.parse(source)
if source == original:
    raise SystemExit("ABORT: no changes generated")

backup = path.with_name(path.name + ".bak-explicit-verifier-config")
if backup.exists():
    raise SystemExit(f"ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(source)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("CLAIM_TRANSPORT_VERIFIER_CONFIG_PROPAGATION_ADDED")
print("AST_PARSE_PASS")
PY
