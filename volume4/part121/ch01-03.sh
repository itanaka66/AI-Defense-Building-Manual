# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 1: Checking the Current Behavior
# Section: 1.2 What Remains After a Failure Partway
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify what schema remains when adding a column fails
# Changes: yes (only in memory of the temporary DB; the shadow itself and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import VERIFICATION_SCHEMA

conn = sqlite3.connect(":memory:")

conn.execute("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY
)
""")

conn.executescript(VERIFICATION_SCHEMA)

try:
    conn.execute("""
        ALTER TABLE execution_verifications
        ADD COLUMN verifier_principal_id TEXT
    """)
except sqlite3.Error as exc:
    print("simulated_failure:", type(exc).__name__, str(exc))

objects = conn.execute("""
    SELECT type, name
    FROM sqlite_master
    WHERE name LIKE 'execution_verifications%'
       OR name LIKE 'trg_execution_verifications%'
    ORDER BY type, name
""").fetchall()

print("objects_after_failure:", objects)
print("in_transaction:", conn.in_transaction)

conn.close()
PY
