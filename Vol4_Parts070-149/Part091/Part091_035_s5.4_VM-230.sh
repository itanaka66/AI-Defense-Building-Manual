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
