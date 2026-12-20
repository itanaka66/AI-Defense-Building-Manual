# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 2: Checking on a Temporary DB
# Section: 2.4 Checking Production and the Full Test Suite
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== SMTP ENABLE FLAG ====="
grep -E '^AIDM_SMTP_ENABLED=' /etc/ai-defense-manager/smtp.env \
  | sed 's/=.*/=<value hidden>/'

echo
echo "===== NOTIFICATION WORKER UNITS ====="
for unit in \
  ai-defense-notification-worker.service \
  ai-defense-notification-worker.timer
do
  if systemctl list-unit-files --no-legend "$unit" 2>/dev/null \
      | grep -q "$unit"; then
    systemctl is-enabled "$unit" 2>/dev/null || true
    systemctl is-active "$unit" 2>/dev/null || true
  else
    echo "$unit: NOT_INSTALLED"
  fi
done

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager

echo
echo "===== PRODUCTION DATABASE READ-ONLY CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"

with sqlite3.connect(uri, uri=True) as conn:
    print("DB_EXISTS:", db.is_file())
    print("DB_SIZE_BYTES:", db.stat().st_size)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])

    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    print("TABLE_notification_outbox:",
          "PRESENT" if "notification_outbox" in tables else "ABSENT")

    if "notification_outbox" in tables:
        rows = conn.execute("""
            SELECT status, COUNT(*)
            FROM notification_outbox
            GROUP BY status
            ORDER BY status
        """).fetchall()
        print("OUTBOX_STATUS_COUNTS:", rows)
PY
