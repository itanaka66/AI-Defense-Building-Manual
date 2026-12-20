# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 4: Checks Before Putting It into Production
# Section: 4.1 The Production DB
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root (via sudo)
# Target: production DB /opt/ai-defense-manager/data/ai-defense.db
# Purpose: check the state of the existing DB before adding the verification table
# Read-only: SQLite mode=ro. No DB or service changes

set -e

sudo -u ai-defense /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

path = "/opt/ai-defense-manager/data/ai-defense.db"
uri = f"file:{path}?mode=ro"

conn = sqlite3.connect(uri, uri=True)
conn.row_factory = sqlite3.Row

print("===== DATABASE INTEGRITY =====")
print(conn.execute("PRAGMA integrity_check").fetchone()[0])

print("\n===== EXECUTION TABLES =====")
for table in ("execution_records", "execution_verifications", "audit_logs"):
    row = conn.execute(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        (table,),
    ).fetchone()
    print(f"{table}: {'EXISTS' if row else 'ABSENT'}")
    if row:
        for col in conn.execute(f"PRAGMA table_info({table})"):
            print(" ", col["name"], col["type"], "NOT NULL=", col["notnull"])

print("\n===== EXECUTION RECORD STATUS COUNTS =====")
for row in conn.execute(
    "SELECT status, COUNT(*) AS count "
    "FROM execution_records GROUP BY status ORDER BY status"
):
    print(row["status"], row["count"])

print("\n===== EXECUTION VERIFICATION OBJECTS =====")
for row in conn.execute(
    """
    SELECT type, name, sql
    FROM sqlite_master
    WHERE tbl_name='execution_verifications'
    ORDER BY type, name
    """
):
    print(row["type"], row["name"], row["sql"])

print("\n===== FOREIGN KEY CHECK =====")
print([dict(row) for row in conn.execute("PRAGMA foreign_key_check")])

conn.close()
PY
