# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 1: Passing to the Main Code
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("app/services/execution_gateway.py")
source = path.read_text()
original = source

def replace_once(old, new, label):
    global source
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT {label}: expected 1 occurrence, found {count}")
    source = source.replace(old, new, 1)

replace_once(
    "def _require_valid_firewall_inspect_evidence(\n    conn: sqlite3.Connection,\n    execution_id: str,\n) -> None:",
    "def _require_valid_firewall_inspect_evidence(\n    conn: sqlite3.Connection,\n    execution_id: str,\n    verifier_config=None,\n) -> None:",
    "gate helper signature",
)
replace_once(
    "            claim_id=row[\"claim_id\"],\n        )",
    "            claim_id=row[\"claim_id\"],\n            verifier_config=verifier_config,\n        )",
    "gate verifier forwarding",
)
replace_once(
    "def start_execution_from_database(\n    execution_id: str,\n    executor_id: str,\n    executor_principal_id: str | None = None,\n) -> dict:\n    \"\"\"Start execution after validating the remote firewall claim when required.\"\"\"\n    from app.services.analysis_history import _connection\n\n    with _connection() as conn:\n        conn.execute(\"BEGIN IMMEDIATE\")\n        _require_valid_firewall_claim(conn, execution_id)\n        _require_valid_firewall_inspect_evidence(conn, execution_id)\n        return start_execution(\n            conn,\n            execution_id,\n            executor_id,\n            executor_principal_id=executor_principal_id,\n        )",
    "def start_execution_from_database(\n    execution_id: str,\n    executor_id: str,\n    executor_principal_id: str | None = None,\n    *,\n    db_path=None,\n    verifier_config=None,\n) -> dict:\n    \"\"\"Start execution after validating the remote firewall claim when required.\"\"\"\n    from app.services.analysis_history import _connection, _connection_for_path\n\n    connection = _connection() if db_path is None else _connection_for_path(Path(db_path))\n    with connection as conn:\n        conn.execute(\"BEGIN IMMEDIATE\")\n        _require_valid_firewall_claim(conn, execution_id)\n        _require_valid_firewall_inspect_evidence(\n            conn,\n            execution_id,\n            verifier_config=verifier_config,\n        )\n        return start_execution(\n            conn,\n            execution_id,\n            executor_id,\n            executor_principal_id=executor_principal_id,\n        )",
    "database wrapper",
)

ast.parse(source)
if source == original:
    raise SystemExit("ABORT: no changes generated")

backup = path.with_name(path.name + ".bak-explicit-test-db-verifier")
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
print("EXECUTION_GATE_EXPLICIT_DB_AND_VERIFIER_CONFIG_ADDED")
print("AST_PARSE_PASS")
PY
