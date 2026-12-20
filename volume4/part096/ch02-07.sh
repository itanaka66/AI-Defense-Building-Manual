# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.4 Checks Before Starting
# Run on: VM 230
# Script 7 of chapter 2 in this part

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== EXECUTION SCHEMA MIGRATION ====="
grep -n -A240 -B20 \
  'def migrate_execution_schema' \
  "$SHADOW/app/services/execution_gateway.py"

echo
echo "===== EXECUTION TABLE DDL REFERENCES ====="
grep -n -E -B5 -A12 \
  'CREATE TABLE|ALTER TABLE|DROP TABLE|RENAME TO|INSERT INTO.*execution' \
  "$SHADOW/app/services/execution_gateway.py" | head -180

echo
echo "===== SHADOW DB EXECUTION SCHEMA ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - \
  "$SHADOW/data/ai-defense-shadow.db" <<'PY'
import sqlite3
import sys

conn = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
try:
    row = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type='table' AND name='execution_records'"
    ).fetchone()
    print(row[0] if row else "execution_records: NOT FOUND")
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
finally:
    conn.close()
PY
