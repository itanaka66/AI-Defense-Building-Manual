# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.4 Checking the Next Scheduled Run
# Run on: VM 230
# Script 7 of chapter 5 in this part

echo "===== CURRENT UTC ====="
date -u

echo
echo "===== SERVICE EXECUTION ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp \
  -p ExecMainStatus \
  --no-pager

echo
echo "===== RECENT LOG ====="
journalctl -u ai-defense-dependency-monitor.service \
  --since "5 minutes ago" --no-pager -o short-iso

echo
echo "===== OUTBOX COUNT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print(conn.execute(
        "SELECT COUNT(*) FROM notification_outbox"
    ).fetchone()[0])
PY
