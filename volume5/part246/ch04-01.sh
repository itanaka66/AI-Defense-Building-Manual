# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 4: Including It in DB Initialization
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text(encoding="utf-8")

old = '''            from app.services.firewall_claim_outbox import initialize_schema as initialize_firewall_claim_outbox_schema
            initialize_firewall_claim_outbox_schema(conn)
            from app.services.firewall_claim_notification import initialize_schema as initialize_firewall_claim_notification_schema
'''

new = '''            from app.services.firewall_claim_outbox import initialize_schema as initialize_firewall_claim_outbox_schema
            initialize_firewall_claim_outbox_schema(conn)
            from app.services.firewall_inspect_evidence_store import initialize_schema as initialize_firewall_inspect_evidence_store_schema
            initialize_firewall_inspect_evidence_store_schema(conn)
            from app.services.firewall_claim_notification import initialize_schema as initialize_firewall_claim_notification_schema
'''

if source.count(old) != 1:
    raise SystemExit(
        f"PATCH_ABORT: expected one insertion point, found {source.count(old)}"
    )

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))
compile(updated, str(path), "exec")

backup = path.with_name(path.name + ".bak-inspect-evidence-store")
if backup.exists():
    raise SystemExit(f"PATCH_ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(
    prefix=path.name + ".",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except BaseException:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print("PATCH_APPLIED")
print("BACKUP", backup)
print("AST_PARSE_PASS")
print("COMPILE_PASS")
PY
