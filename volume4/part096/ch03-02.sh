# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 3: Starting the Shadow API
# Run on: VM 230
# Script 2 of chapter 3 in this part

SHADOW=/var/tmp/ai-defense-manager-shadow
DB="$SHADOW/data/ai-defense-shadow.db"

echo "===== SHADOW PROCESS ====="
PID=$(cat "$SHADOW/data/uvicorn.pid")
ps -p "$PID" -o pid,user,etime,args

echo
echo "===== PRODUCTION PROCESS ====="
ps -p 724 -o pid,user,lstart,etime,args

echo
echo "===== SHADOW AUTHENTICATION TEST ====="
curl --max-time 5 -sS -i \
  http://127.0.0.1:8001/api/v1/wazuh/events

echo
echo "===== PRODUCTION HEALTH ====="
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "===== SHADOW DATABASE COUNTS ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$DB" <<'PY'
import sqlite3
import sys

conn = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
try:
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
    for table in (
        "analysis_runs", "analysis_evidence", "action_proposals",
        "action_approvals", "audit_logs", "execution_records",
        "notification_outbox",
    ):
        count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
        print(f"ROWS_{table}: {count}")
finally:
    conn.close()
PY
