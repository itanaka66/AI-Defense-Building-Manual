# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/firewall_authorization_transport.py")
source = path.read_text()
backup = path.with_name(path.name + ".bak-db-path")
if backup.exists():
    raise SystemExit(f"BACKUP_ALREADY_EXISTS: {backup}")

old_import = "from app.services.analysis_history import _connection\n"
new_import = (
    "from app.services.analysis_history import "
    "_connection, _connection_for_path\n"
)
if source.count(old_import) != 1:
    raise SystemExit("IMPORT_OCCURRENCE_MISMATCH")

old_constants = "MAX_RESPONSE_BYTES = 4096\n"
new_constants = '''MAX_RESPONSE_BYTES = 4096


def _db_connection(db_path):
    if db_path is None:
        return _connection()
    return _connection_for_path(db_path)
'''
if source.count(old_constants) != 1:
    raise SystemExit("CONSTANT_ANCHOR_MISMATCH")

old_send_signature = "def send_pending_authorizations(*, limit: int = 10) -> dict:\n"
new_send_signature = (
    "def send_pending_authorizations(*, limit: int = 10, db_path=None) -> dict:\n"
)
old_reconcile_signature = "def reconcile_unknown_authorizations(*, limit: int = 10) -> dict:\n"
new_reconcile_signature = (
    "def reconcile_unknown_authorizations(*, limit: int = 10, db_path=None) -> dict:\n"
)

if source.count(old_send_signature) != 1:
    raise SystemExit("SEND_SIGNATURE_MISMATCH")
if source.count(old_reconcile_signature) != 1:
    raise SystemExit("RECONCILE_SIGNATURE_MISMATCH")

connection_count = source.count("with _connection() as conn:")
if connection_count != 8:
    raise SystemExit(f"CONNECTION_OCCURRENCE_MISMATCH: {connection_count}")

updated = source.replace(old_import, new_import)
updated = updated.replace(old_constants, new_constants)
updated = updated.replace(old_send_signature, new_send_signature)
updated = updated.replace(old_reconcile_signature, new_reconcile_signature)
updated = updated.replace(
    "with _connection() as conn:",
    "with _db_connection(db_path) as conn:",
)
ast.parse(updated)

shutil.copy2(path, backup)
fd, temporary = tempfile.mkstemp(
    prefix=path.name + ".",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w") as stream:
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

print("BACKUP_CREATED", backup)
print("AUTHORIZATION_DB_PATH_SUPPORT_ADDED")
print("CONNECTIONS_REPLACED", connection_count)
print("AST_PARSE_PASS")
PY
