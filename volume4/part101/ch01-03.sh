# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 1: The Verification Table
# Section: 1.3 Making It Append-Only
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow environment only
# Purpose: make the verification history append-only and confirm UPDATE/DELETE are rejected
# Changes: shadow Python source and shadow DB triggers only

set -e
cd /var/tmp/ai-defense-manager-shadow

# Add append-only triggers to the schema
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification.py")
source = path.read_text()

anchor = 'CREATE INDEX IF NOT EXISTS idx_execution_verifications_result\n    ON execution_verifications(result, verified_at);\n'
addition = anchor + """
CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_update
BEFORE UPDATE ON execution_verifications
BEGIN
    SELECT RAISE(ABORT, 'execution verification records are immutable');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_delete
BEFORE DELETE ON execution_verifications
BEGIN
    SELECT RAISE(ABORT, 'execution verification records are immutable');
END;
"""

if source.count(anchor) != 1:
    raise SystemExit("ABORT: schema anchor is not unique")

path.write_text(source.replace(anchor, addition, 1))
print("APPEND_ONLY_TRIGGERS_ADDED_TO_SOURCE")
PY

echo
echo "===== APPLY SHADOW SCHEMA ====="
runuser -u ai-defense -- env PYTHONPATH="$PWD" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.analysis_history import initialize_database, DB_PATH

initialize_database()

conn = sqlite3.connect(DB_PATH)
print("TRIGGERS:")
for row in conn.execute(
    "SELECT name FROM sqlite_master "
    "WHERE type='trigger' AND tbl_name='execution_verifications' "
    "ORDER BY name"
):
    print(row[0])

print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
conn.close()
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification.py \
  app/services/analysis_history.py
