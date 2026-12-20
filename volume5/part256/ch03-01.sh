# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 3: Creating the Tables in the Production DB
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.firewall_inspect_attempt import initialize_schema as init_attempt
from app.services.firewall_inspect_evidence_store import initialize_schema as init_evidence

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
backup = db.with_name("ai-defense.db.bak-inspect-schema-20261220")

if backup.exists():
    raise SystemExit(f"ABORT_BACKUP_ALREADY_EXISTS: {backup}")

with sqlite3.connect(db, timeout=30) as source:
    with sqlite3.connect(backup) as target:
        source.backup(target)

if not backup.is_file() or backup.stat().st_size == 0:
    raise SystemExit("ABORT_BACKUP_INVALID")

conn = sqlite3.connect(db, timeout=30)
conn.row_factory = sqlite3.Row
try:
    conn.execute("PRAGMA foreign_keys = OFF")
    conn.execute("BEGIN IMMEDIATE")
    init_attempt(conn)
    init_evidence(conn)

    violations = conn.execute("PRAGMA foreign_key_check").fetchall()
    if violations:
        raise RuntimeError(f"FOREIGN_KEY_CHECK_FAILED: {violations!r}")

    conn.commit()
except Exception:
    if conn.in_transaction:
        conn.rollback()
    raise
finally:
    conn.close()

with sqlite3.connect(db) as check:
    tables = {
        row[0]
        for row in check.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }

required = {"firewall_inspect_attempts", "firewall_inspect_evidence"}
if not required.issubset(tables):
    raise SystemExit(f"SCHEMA_VERIFY_FAILED: missing={sorted(required - tables)}")

print("BACKUP_CREATED", backup, backup.stat().st_size)
print("INSPECT_ATTEMPT_SCHEMA_INITIALIZED")
print("INSPECT_EVIDENCE_SCHEMA_INITIALIZED")
print("FOREIGN_KEY_CHECK_PASS")
print("SCHEMA_VERIFY_PASS")
PY
