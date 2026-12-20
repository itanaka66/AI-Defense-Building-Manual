# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 3: Keeping History from the Monitoring CLI
# Section: 3.2 Adding --history-db
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1 \
  | tail -35

echo
echo "===== DATABASE FILE METADATA ====="
stat -c 'path=%n size=%s mode=%a owner=%U:%G mtime=%y' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== HISTORY TABLES (READ ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = path.resolve().as_uri() + "?mode=ro"
with sqlite3.connect(uri, uri=True, timeout=2) as conn:
    conn.execute("PRAGMA query_only=ON")
    names = {
        row[0]
        for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
for name in ("dependency_monitor_history", "dependency_monitor_state"):
    print(f"{name}: {'PRESENT' if name in names else 'NOT_PRESENT'}")
PY

echo
echo "===== TIMER / SERVICE CONFIGURATION ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service -p ExecStart -p ReadWritePaths -p ReadOnlyPaths --no-pager

echo
echo "===== CHECK COMPLETE ====="
