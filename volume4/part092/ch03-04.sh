# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 3: Running It in Production
# Section: 3.4 Sending a Recovery Email
# Run on: VM 230
# Script 4 of chapter 3 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== INSERT RECOVERY TEST EVENT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from datetime import datetime, timezone
from app.services.notification_outbox import enqueue_dependency_transition

db = "/opt/ai-defense-manager/data/ai-defense.db"
occurred_at = datetime.now(timezone.utc).isoformat()

with sqlite3.connect(db) as conn:
    enqueue_dependency_transition(
        conn,
        {"dependency": "ollama", "from": "down", "to": "up"},
        occurred_at,
    )

with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts
        FROM notification_outbox
        WHERE occurred_at = ?
    """, (occurred_at,)).fetchall()
    print("INSERTED_RECOVERY_EVENTS:", rows)
    assert len(rows) == 1 and rows[0][3] == "pending"
PY

echo
echo "===== RUN WORKER ONCE ====="
systemctl start ai-defense-notification-worker.service

echo
echo "===== WORKER RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-notification-worker.service \
  --since "2 minutes ago" --no-pager -o cat

echo
echo "===== OUTBOX STATE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts,
               lease_token, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 3
    """).fetchall()
    for row in rows:
        print("OUTBOX_ROW:", row)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true
