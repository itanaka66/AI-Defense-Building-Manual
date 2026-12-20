# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 4: Putting It into Production
# Section: 4.4 Checking the Results of the Scheduled Run
# Run on: VM 230
# Script 6 of chapter 4 in this part

echo "===== DEPENDENCY MONITOR RECENT JOURNAL ====="
journalctl -u ai-defense-dependency-monitor.service \
  --no-pager -n 35 -o short-iso

echo
echo "===== EFFECTIVE SERVICE CONFIG ====="
systemctl show ai-defense-dependency-monitor.service \
  -p User -p Group -p ExecStart \
  -p ProtectSystem -p PrivateTmp \
  -p ReadWritePaths -p ReadOnlyPaths \
  -p Result -p ExecMainStatus --no-pager

echo
echo "===== PRODUCTION HISTORY COUNTS (READ ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    for table in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
    ):
        print(f"{table}:",
              conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0])

    print("LATEST_HISTORY:")
    for row in conn.execute("""
        SELECT checked_at, dependency, status, code
        FROM dependency_monitor_history
        ORDER BY id DESC LIMIT 6
    """):
        print(row)
PY
