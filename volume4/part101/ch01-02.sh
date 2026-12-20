# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 1: The Verification Table
# Section: 1.2 Creating It in the Shadow DB
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root (Python processing as ai-defense)
# Target: shadow environment only
# Purpose: check double initialization, structure, foreign key and DB integrity of the verification table
# Changes: create a new table in the shadow DB (existing data is not changed)

set -e
cd /var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$PWD" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.analysis_history import initialize_database, DB_PATH

initialize_database()
initialize_database()

conn = sqlite3.connect(DB_PATH)
conn.row_factory = sqlite3.Row

row = conn.execute(
    "SELECT sql FROM sqlite_master "
    "WHERE type='table' AND name='execution_verifications'"
).fetchone()

print("TABLE_EXISTS:", row is not None)
if row:
    print("TABLE_SQL:", row["sql"])

print("COLUMNS:")
for item in conn.execute("PRAGMA table_info(execution_verifications)"):
    print(item["name"], item["type"], "NOT_NULL=", item["notnull"])

print("FOREIGN_KEYS:")
for item in conn.execute("PRAGMA foreign_key_list(execution_verifications)"):
    print(dict(item))

print("INDEXES:")
for item in conn.execute("PRAGMA index_list(execution_verifications)"):
    print(item["name"])

print("ROW_COUNT:", conn.execute(
    "SELECT COUNT(*) FROM execution_verifications"
).fetchone()[0])

print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
conn.close()
PY
