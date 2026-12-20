# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 3: Running It in Production
# Section: 3.5 Starting the Timer
# Run on: VM 230
# Script 5 of chapter 3 in this part

set -euo pipefail

echo "===== START NOTIFICATION WORKER TIMER ====="
systemctl start ai-defense-notification-worker.timer

echo
echo "===== ENABLED / ACTIVE ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer

echo
echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all ai-defense-notification-worker.timer --no-pager

echo
echo "===== WORKER UNIT STATUS ====="
systemctl status ai-defense-notification-worker.service --no-pager -l | head -25

echo
echo "===== DEPENDENCY MONITOR PRESERVED ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """).fetchall()
    print("OUTBOX_STATUS_COUNTS:", rows)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY
