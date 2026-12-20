# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 4: Putting It into Production
# Section: 4.1 Compatibility with the Production Schema
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== PRODUCTION AUDIT LOG SCHEMA (READ ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = db.resolve().as_uri() + "?mode=ro"

with sqlite3.connect(uri, uri=True) as conn:
    conn.execute("PRAGMA query_only=ON")
    for table in ("audit_logs", "dependency_monitor_history",
                  "dependency_monitor_state"):
        print(f"\n[{table}]")
        rows = conn.execute(
            f"PRAGMA table_info({table})"
        ).fetchall()
        if not rows:
            print("NOT_PRESENT")
        for row in rows:
            print(f"{row[1]}: {row[2]} "
                  f"notnull={row[3]} pk={row[5]}")
PY

echo
echo "===== HISTORY AUDIT INSERT IMPLEMENTATION ====="
grep -n -A24 -B12 'dependency_up\|dependency_down\|INSERT INTO audit_logs' \
  app/services/dependency_history.py

echo
echo "===== HISTORY SCHEMA / VALIDATION ====="
grep -n -A18 -B5 'CREATE TABLE\|def initialize_dependency_history\|def record_dependency_check' \
  app/services/dependency_history.py

echo
echo "===== INSPECTION COMPLETE ====="
