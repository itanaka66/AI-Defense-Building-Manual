# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 1: Checking the Current Behavior
# Section: 1.2 What Remains After a Failure Partway
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the transaction state after execution verification schema initialization
# Changes: yes (only in memory of the temporary DB; the shadow itself and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row

conn.execute("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY
)
""")

initialize_execution_verification_schema(conn)

print("in_transaction:", conn.in_transaction)
print("schema_objects:")
for row in conn.execute("""
    SELECT type, name
    FROM sqlite_master
    WHERE name LIKE 'execution_verifications%'
       OR name LIKE 'trg_execution_verifications%'
    ORDER BY type, name
"""):
    print(tuple(row))

conn.close()
PY
