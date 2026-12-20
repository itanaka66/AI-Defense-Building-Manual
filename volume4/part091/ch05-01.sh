# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.1 Prior Checks and a Backup
# Run on: VM 230
# Script 1 of chapter 5 in this part

cd /opt/ai-defense-manager

echo "===== DATABASE PREFLIGHT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
print("DB_EXISTS:", db.is_file())

if not db.is_file():
    raise SystemExit("ABORT: production DB not found")

st = db.stat()
print("DB_SIZE_BYTES:", st.st_size)
print("DB_MODE:", oct(st.st_mode & 0o777))
print("DB_OWNER_UID:", st.st_uid, "GID:", st.st_gid)

vfs = os.statvfs(db.parent)
print("DATA_FREE_BYTES:", vfs.f_bavail * vfs.f_frsize)

uri = f"file:{db}?mode=ro"
with sqlite3.connect(uri, uri=True) as conn:
    print("JOURNAL_MODE:", conn.execute(
        "PRAGMA journal_mode"
    ).fetchone()[0])
    print("INTEGRITY_CHECK:", conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0])

    tables = {
        row[0] for row in conn.execute("""
            SELECT name FROM sqlite_master
            WHERE type='table'
        """)
    }
    indexes = {
        row[0] for row in conn.execute("""
            SELECT name FROM sqlite_master
            WHERE type='index'
        """)
    }

    for name in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
        "notification_outbox",
    ):
        print(f"TABLE_{name}:", "PRESENT" if name in tables else "ABSENT")

    for name in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
        "notification_outbox",
    ):
        if name in tables:
            count = conn.execute(
                f'SELECT COUNT(*) FROM "{name}"'
            ).fetchone()[0]
            print(f"ROWS_{name}:", count)

    print("OUTBOX_INDEXES:",
          sorted(x for x in indexes if "notification" in x or "outbox" in x))
PY

echo
echo "===== OUTBOX SCHEMA INITIALIZER ====="
sed -n '1,100p' app/services/notification_outbox.py
