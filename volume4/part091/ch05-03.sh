# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.2 Creating the Table
# Run on: VM 230
# Script 3 of chapter 5 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.notification_outbox import initialize_notification_outbox

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"
preserved_tables = (
    "dependency_monitor_history",
    "dependency_monitor_state",
    "audit_logs",
)

def read_counts():
    with sqlite3.connect(uri, uri=True) as conn:
        return {
            table: conn.execute(
                f'SELECT COUNT(*) FROM "{table}"'
            ).fetchone()[0]
            for table in preserved_tables
        }

before = read_counts()
initialize_notification_outbox(db)

with sqlite3.connect(uri, uri=True) as conn:
    integrity = conn.execute("PRAGMA integrity_check").fetchone()[0]
    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    indexes = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='index'"
        )
    }
    columns = [
        row[1] for row in conn.execute(
            "PRAGMA table_info(notification_outbox)"
        )
    ]
    outbox_rows = conn.execute(
        "SELECT COUNT(*) FROM notification_outbox"
    ).fetchone()[0]

after = read_counts()

print("OUTBOX_TABLE:", "PRESENT" if "notification_outbox" in tables else "ABSENT")
print("OUTBOX_INDEX:", "PRESENT" if "idx_notification_outbox_due" in indexes else "ABSENT")
print("OUTBOX_COLUMNS:", columns)
print("OUTBOX_ROWS:", outbox_rows)
print("INTEGRITY_CHECK:", integrity)
print("PRESERVED_COUNTS_BEFORE:", before)
print("PRESERVED_COUNTS_AFTER:", after)
print("EXISTING_DATA_UNCHANGED:", before == after)

if (
    "notification_outbox" not in tables
    or "idx_notification_outbox_due" not in indexes
    or outbox_rows != 0
    or integrity != "ok"
    or before != after
):
    raise SystemExit("SCHEMA_VERIFICATION=FAILED")

print("SCHEMA_VERIFICATION=PASS")
PY
