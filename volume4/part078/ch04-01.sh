# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 4: Adding the Execution Record Table to the Production DB
# Section: 4.1 The Current DB
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE / BACKUP METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  /opt/ai-defense-manager/data/ai-defense.db \
  /root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db

echo
echo "===== 2. READ-ONLY SCHEMA ====="
python3 - <<'PY'
import sqlite3

p = "/opt/ai-defense-manager/data/ai-defense.db"
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
for table in ("analysis_runs", "action_proposals", "action_approvals",
              "audit_logs", "execution_records"):
    rows = c.execute(f'PRAGMA table_info("{table}")').fetchall()
    print(f"{table}: " + (
        ", ".join(f"{r[1]}:{r[2]}" for r in rows) if rows else "ABSENT"
    ))
c.close()
PY

echo
echo "===== 3. INITIALIZATION SOURCE ====="
grep -n -A30 -B5 -E \
  'def initialize_database|CREATE TABLE IF NOT EXISTS action_proposals|ALTER TABLE audit_logs|execution_records' \
  app/services/analysis_history.py

echo
echo "===== 4. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
