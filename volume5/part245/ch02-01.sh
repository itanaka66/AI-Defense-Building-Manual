# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 2: Fixing the Sending Process
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path

path = Path("app/services/firewall_claim_transport.py")
source = path.read_text(encoding="utf-8")

old_import = "from app.services.analysis_history import _connection"
new_import = (
    "from app.services.analysis_history import "
    "_connection, _connection_for_path"
)
assert source.count(old_import) == 1
source = source.replace(old_import, new_import, 1)

anchor = "class FirewallClaimTransportError(Exception):\n    pass\n"
helper = anchor + (
    "\n\ndef _db_connection(db_path):\n"
    "    if db_path is None:\n"
    "        return _connection()\n"
    "    return _connection_for_path(db_path)\n"
)
assert source.count(anchor) == 1
source = source.replace(anchor, helper, 1)

for old, new in (
    ("def send_pending_claims(*, limit=10):",
     "def send_pending_claims(*, limit=10, db_path=None):"),
    ("def reconcile_unknown_claims(*, limit=10):",
     "def reconcile_unknown_claims(*, limit=10, db_path=None):"),
):
    assert source.count(old) == 1
    source = source.replace(old, new, 1)

assert source.count("with _connection() as conn:") == 5
source = source.replace(
    "with _connection() as conn:",
    "with _db_connection(db_path) as conn:",
)
assert source.count("with _db_connection(db_path) as conn:") == 5
ast.parse(source)

backup = path.with_name(path.name + ".bak-dbpath")
assert not backup.exists()
temporary = path.with_name(path.name + ".tmp-dbpath")
assert not temporary.exists()

backup.write_text(path.read_text(encoding="utf-8"), encoding="utf-8")
try:
    with temporary.open("x", encoding="utf-8") as stream:
        stream.write(source)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except Exception:
    temporary.unlink(missing_ok=True)
    raise

print("TRANSPORT_DB_PATH_PATCH_PASS")
print("CONNECTION_SITES_REPLACED=5")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
PY
