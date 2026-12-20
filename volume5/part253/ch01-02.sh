# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 1: Passing to the Main Code
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("app/services/firewall_inspect_evidence_store.py")
source = path.read_text()
original = source

def replace_once(old, new, label):
    global source
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT {label}: expected 1 occurrence, found {count}")
    source = source.replace(old, new, 1)

replace_once(
    "    nonce,\n    raw_response,\n):\n    if not isinstance(conn, sqlite3.Connection)",
    "    nonce,\n    raw_response,\n    verifier_config=None,\n):\n    try:\n        config = verifier._resolve_verifier_config(verifier_config)\n    except verifier.FirewallInspectEvidenceError as exc:\n        raise FirewallInspectEvidenceStoreError(\"Invalid Inspect verifier configuration\") from exc\n\n    if not isinstance(conn, sqlite3.Connection)",
    "save config argument",
)
replace_once(
    "                nonce=nonce,\n                now=current,\n            )",
    "                nonce=nonce,\n                now=current,\n                verifier_config=config,\n            )",
    "save verifier forwarding",
)
replace_once(
    "                verifier.EXPECTED_KEY_ID,\n",
    "                config.key_id,\n",
    "persist selected key id",
)
replace_once(
    "    claim_id,\n    now=None,\n):\n    row = get_evidence_for_execution(",
    "    claim_id,\n    now=None,\n    verifier_config=None,\n):\n    try:\n        config = verifier._resolve_verifier_config(verifier_config)\n    except verifier.FirewallInspectEvidenceError as exc:\n        raise FirewallInspectEvidenceStoreError(\"Invalid Inspect verifier configuration\") from exc\n\n    row = get_evidence_for_execution(",
    "stored config argument",
)
replace_once(
    '        row["key_id"] != verifier.EXPECTED_KEY_ID\n',
    '        row["key_id"] != config.key_id\n',
    "stored key id comparison",
)
replace_once(
    "            nonce=row[\"nonce\"],\n            now=current,\n        )",
    "            nonce=row[\"nonce\"],\n            now=current,\n            verifier_config=config,\n        )",
    "stored verifier forwarding",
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
print("EVIDENCE_STORE_CONFIG_PROPAGATION_ADDED")
print("AST_PARSE_PASS")
PY
