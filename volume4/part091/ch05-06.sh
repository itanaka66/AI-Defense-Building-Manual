# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.4 Checking the Next Scheduled Run
# Run on: VM 230
# Script 6 of chapter 5 in this part

echo "===== TIMER ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l | head -18

echo
echo "===== LAST MONITOR SERVICE RESULT ====="
systemctl status ai-defense-dependency-monitor.service --no-pager -l | head -24

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("INTEGRITY:", conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0])

    print("OUTBOX_TOTAL:", conn.execute(
        "SELECT COUNT(*) FROM notification_outbox"
    ).fetchone()[0])

    print("OUTBOX_BY_STATUS:")
    for row in conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status
        ORDER BY status
    """):
        print(row)

    print("DEPENDENCY_STATES:")
    for row in conn.execute("""
        SELECT dependency, health_status, consecutive_failures
        FROM dependency_monitor_state
        ORDER BY dependency
    """):
        print(row)

    print("LATEST_EVENTS:")
    for row in conn.execute("""
        SELECT event_type, dependency, status, occurred_at
        FROM notification_outbox
        ORDER BY id DESC
        LIMIT 5
    """):
        print(row)
PY
