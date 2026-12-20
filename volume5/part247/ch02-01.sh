# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 2: Effects on Other Actions
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && /usr/bin/python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text(encoding="utf-8")

old = '''    """Require fresh, signed, actionable read-only Inspect evidence."""
    from app.services import firewall_inspect_evidence_store as evidence_store

    try:
'''
new = '''    """Require fresh, signed, actionable read-only Inspect evidence."""
    execution = conn.execute(
        "SELECT action_type FROM execution_records WHERE execution_id = ?",
        (execution_id,),
    ).fetchone()

    if execution is None or execution["action_type"] != "temporary_block_ip":
        return

    from app.services import firewall_inspect_evidence_store as evidence_store

    try:
'''
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORT: Evidence Gate entry anchor count mismatch")

updated = source.replace(old, new)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-inspect-evidence-action-scope")
if backup.exists():
    raise SystemExit("PATCH_ABORT: backup already exists")
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(
    prefix=".execution_gateway.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("BACKUP_CREATED", backup)
print("AST_PARSE_PASS")
print("NON_FIREWALL_ACTIONS_BYPASS_EVIDENCE_GATE")
PY
