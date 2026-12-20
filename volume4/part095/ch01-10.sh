# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.3 DB Processing at Startup
# Run on: VM 230
# Script 10 of chapter 1 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"

conn = sqlite3.connect(uri, uri=True)
try:
    print("DB_EXISTS:", db.exists())
    print("DB_SIZE_BYTES:", db.stat().st_size)

    row = conn.execute("""
        SELECT sql
        FROM sqlite_master
        WHERE type = 'table' AND name = 'execution_records'
    """).fetchone()

    if row is None:
        print("EXECUTION_RECORDS: ABSENT")
        print("MIGRATION_REQUIRED: TABLE_CREATION_ONLY")
    else:
        sql = row[0] or ""
        required = (
            "'cancel_requested'", "'cancelled'",
            "'timed_out'", "'recovery_required'",
        )
        missing = [value for value in required if value not in sql.lower()]
        print("EXECUTION_RECORDS: PRESENT")
        print("REQUIRED_STATUSES_PRESENT:", not missing)
        print("MISSING_STATUSES:", ",".join(missing) if missing else "NONE")
        print("ROW_COUNT:", conn.execute(
            "SELECT COUNT(*) FROM execution_records"
        ).fetchone()[0])

    print("INTEGRITY_CHECK:", conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0])
finally:
    conn.close()
PY
