# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 2: INSERT Triggers
# Section: 2.3 Applying Them to the Shadow DB
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply and check the new INSERT constraint triggers on the shadow DB
# Changes: shadow DB only (DDL triggers added)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

conn = sqlite3.connect("data/ai-defense-shadow.db")
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")

initialize_execution_verification_schema(conn)

rows = conn.execute("""
SELECT name
FROM sqlite_master
WHERE type = 'trigger'
  AND name IN (
    'trg_execution_verifications_require_principal',
    'trg_execution_verifications_valid_evidence_type',
    'trg_execution_verifications_no_update',
    'trg_execution_verifications_no_delete'
  )
ORDER BY name
""").fetchall()

for row in rows:
    print(row["name"])

print("TRIGGER_COUNT=", len(rows))
print("INTEGRITY_CHECK=", conn.execute(
    "PRAGMA integrity_check"
).fetchone()[0])

conn.close()
PY
