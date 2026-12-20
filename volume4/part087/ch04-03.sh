# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 4: Putting It into Production
# Section: 4.2 Adding the Tables to the Production DB
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

from app.services.dependency_history import initialize_dependency_history

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
if not db.is_file():
    raise SystemExit("ABORT: production database not found")

uri = db.resolve().as_uri() + "?mode=ro"
with sqlite3.connect(uri, uri=True) as conn:
    conn.execute("PRAGMA query_only=ON")
    existing = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    audit_before = conn.execute(
        "SELECT COUNT(*) FROM audit_logs"
    ).fetchone()[0]

required = {
    "dependency_monitor_history",
    "dependency_monitor_state",
}
if existing & required:
    raise SystemExit(
        "ABORT: one or more dependency history tables already exist"
    )

initialize_dependency_history(db)

with sqlite3.connect(uri, uri=True) as conn:
    conn.execute("PRAGMA query_only=ON")
    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    indexes = [
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master "
            "WHERE type='index' AND name LIKE 'idx_dependency_history_%'"
        )
    ]
    audit_after = conn.execute(
        "SELECT COUNT(*) FROM audit_logs"
    ).fetchone()[0]

missing = required - tables
if missing:
    raise SystemExit(f"VERIFY FAILED: missing tables {sorted(missing)}")
if audit_before != audit_after:
    raise SystemExit("VERIFY FAILED: audit log row count changed")

print("SCHEMA_INITIALIZATION=SUCCESS")
print("TABLES:", ", ".join(sorted(required)))
print("INDEXES:", ", ".join(sorted(indexes)))
print("AUDIT_ROWS_BEFORE:", audit_before)
print("AUDIT_ROWS_AFTER:", audit_after)
print("EXISTING_DATA_MODIFIED: NO")
PY

echo
echo "===== DATABASE METADATA ====="
stat -c 'size=%s mode=%a owner=%U:%G mtime=%y' \
  /opt/ai-defense-manager/data/ai-defense.db
