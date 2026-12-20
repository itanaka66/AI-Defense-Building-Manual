# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 249 — Chapter 1: The Attempt Record
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text(encoding="utf-8")
old = (
    "            initialize_firewall_claim_outbox_schema(conn)\n"
    "            from app.services.firewall_inspect_evidence_store import initialize_schema as initialize_firewall_inspect_evidence_store_schema\n"
)
new = (
    "            initialize_firewall_claim_outbox_schema(conn)\n"
    "            from app.services.firewall_inspect_attempt import initialize_schema as initialize_firewall_inspect_attempt_schema\n"
    "            initialize_firewall_inspect_attempt_schema(conn)\n"
    "            from app.services.firewall_inspect_evidence_store import initialize_schema as initialize_firewall_inspect_evidence_store_schema\n"
)
count = source.count(old)
if count != 1:
    raise SystemExit(f"REFUSED: expected one insertion point, found {count}")

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))

backup = path.with_name(path.name + ".bak-inspect-attempt-init")
if backup.exists():
    raise SystemExit(f"REFUSED: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temporary, path.stat().st_mode & 0o777)
    os.replace(temporary, path)
except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

ast.parse(path.read_text(encoding="utf-8"), filename=str(path))
print("BACKUP_CREATED", backup.name)
print("ATTEMPT_SCHEMA_INIT_INSERTED")
print("AST_PARSE_PASS")
PY
