# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 1: Checking the DB Migration and Backups
# Section: 1.1 DB Initialization and State Transitions
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE INITIALIZATION ====="
python3 - <<'PY'
from pathlib import Path

p = Path("app/services/analysis_history.py")
s = p.read_text()
start = s.find("def initialize_database")
if start < 0:
    print("INITIALIZE_DATABASE_NOT_FOUND")
else:
    next_def = s.find("\ndef ", start + 1)
    print(s[start:next_def if next_def >= 0 else len(s)])
PY

echo
echo "===== 2. EXECUTION GATEWAY: TABLE DEFINITIONS ====="
grep -nE -C 8 \
  'CREATE TABLE|CREATE INDEX|execution_records|execution_audit' \
  app/services/execution_gateway.py

echo
echo "===== 3. EXECUTION GATEWAY: STATUS TRANSITIONS ====="
grep -nE -C 5 \
  'def .*execution|UPDATE execution_records|INSERT INTO execution_records|status[[:space:]]*=' \
  app/services/execution_gateway.py

echo
echo "===== 4. TRANSACTION CONTROL ====="
grep -nE -C 3 \
  'BEGIN IMMEDIATE|BEGIN|commit\(|rollback\(|with conn|_connection\(' \
  app/services/execution_gateway.py app/services/analysis_history.py

echo
echo "===== 5. BACKUP REFERENCES ====="
grep -R -n -i -E \
  'backup|sqlite.*backup|VACUUM INTO|wal_checkpoint|ai-defense\.db' \
  app scripts tests 2>/dev/null | head -160
