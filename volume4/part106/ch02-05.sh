# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 2: Adding executor_principal_id
# Section: 2.2 Applying It to the Shadow DB
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow DB only
# Purpose: apply and verify the executor_principal_id migration
# Changes: shadow DB only. Production DB and production services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_gateway import migrate_execution_schema

path = "data/ai-defense-shadow.db"
conn = sqlite3.connect(path)

try:
    conn.row_factory = sqlite3.Row

    before = conn.execute(
        "SELECT COUNT(*) FROM execution_records"
    ).fetchone()[0]

    migrate_execution_schema(conn)

    columns = {
        row["name"]
        for row in conn.execute(
            "PRAGMA table_info(execution_records)"
        ).fetchall()
    }
    if "executor_principal_id" not in columns:
        raise RuntimeError("PRINCIPAL_COLUMN_MISSING")

    rows = conn.execute(
        "SELECT execution_id, executor_id, executor_principal_id "
        "FROM execution_records ORDER BY execution_id"
    ).fetchall()

    after = len(rows)
    null_count = sum(
        row["executor_principal_id"] is None for row in rows
    )
    fk_errors = conn.execute(
        "PRAGMA foreign_key_check"
    ).fetchall()
    integrity = conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0]

    migrate_execution_schema(conn)
    after_repeat = conn.execute(
        "SELECT COUNT(*) FROM execution_records"
    ).fetchone()[0]

    print("RECORDS_BEFORE:", before)
    print("RECORDS_AFTER:", after)
    print("PRINCIPAL_COLUMN_PRESENT:", True)
    print("NULL_PRINCIPAL_ROWS:", null_count)
    print("FOREIGN_KEY_ERRORS:", len(fk_errors))
    print("INTEGRITY_CHECK:", integrity)
    print("RECORDS_AFTER_REPEAT:", after_repeat)

    if before != after or after != after_repeat:
        raise RuntimeError("RECORD_COUNT_CHANGED")
    if null_count != after:
        raise RuntimeError("LEGACY_PRINCIPAL_NOT_NULL")
    if fk_errors or integrity != "ok":
        raise RuntimeError("DATABASE_INTEGRITY_FAILED")

    conn.commit()
    print("SHADOW_DB_MIGRATION=PASS")
finally:
    conn.close()
PY
