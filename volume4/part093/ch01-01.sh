# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 1: Examining the Notification Operations
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -euo pipefail

echo "===== NOTIFICATION WORKER TIMER ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer
systemctl list-timers ai-defense-notification-worker.timer --no-pager

echo
echo "===== WORKER RECENT EXECUTIONS ====="
journalctl -u ai-defense-notification-worker.service \
  --since "30 minutes ago" --no-pager -o short-iso \
  | tail -60

echo
echo "===== WORKER ERROR SUMMARY ====="
journalctl -u ai-defense-notification-worker.service \
  --since "24 hours ago" --no-pager -o cat \
  | grep -Ei 'Traceback|ERROR|failed|dead_letter|unconfirmed' \
  || echo "NO_MATCHING_ERROR_LINES"

echo
echo "===== OUTBOX AUDIT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("STATUS_COUNTS:")
    for row in conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """):
        print(row)

    print("RECENT_EVENTS:")
    for row in conn.execute("""
        SELECT id, event_type, dependency, status, attempts,
               available_at, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 10
    """):
        print(row)

    print("PENDING_OR_SENDING:",
          conn.execute("""
              SELECT COUNT(*) FROM notification_outbox
              WHERE status IN ('pending', 'sending')
          """).fetchone()[0])

    print("DEAD_LETTER_COUNT:",
          conn.execute("""
              SELECT COUNT(*) FROM notification_outbox
              WHERE status = 'dead_letter'
          """).fetchone()[0])

    print("INTEGRITY:",
          conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
