echo "===== WORKER SERVICE RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp --no-pager

echo
echo "===== RECENT WORKER LOG ====="
journalctl -u ai-defense-notification-worker.service \
  -n 20 --no-pager -o short-iso

echo
echo "===== TIMER STATUS ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer
systemctl list-timers ai-defense-notification-worker.timer --no-pager

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("OUTBOX_STATUS_COUNTS:", conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """).fetchall())
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY
