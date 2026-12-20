# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 1: The History and Detection Module
# Section: 1.1 The Current Design
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY MONITOR IMPLEMENTATION ====="
sed -n '1,240p' app/services/dependency_monitor.py
echo
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== AUDIT LOG IMPLEMENTATION ====="
grep -R -n -E 'audit_logs|write_audit|record_audit|audit_log' \
  app/services app/api | head -45

echo
echo "===== HISTORY AND FAILURE TRACKING ====="
grep -R -n -E 'consecutive|failure_count|recovery|transition|history|last_status' \
  app/services app/api | head -55

echo
echo "===== DATABASE TABLE SCHEMA (READ ONLY) ====="
./venv/bin/python - <<'PY'
import sqlite3
from app.services.analysis_history import DB_PATH

uri = DB_PATH.resolve().as_uri() + "?mode=ro"
conn = sqlite3.connect(uri, uri=True, timeout=2)
try:
    names = conn.execute(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
    ).fetchall()
    for (name,) in names:
        print(f"\n--- {name} ---")
        rows = conn.execute(
            "SELECT sql FROM sqlite_master WHERE type='table' AND name=?",
            (name,),
        ).fetchone()
        print(rows[0] if rows else "SCHEMA_UNAVAILABLE")
finally:
    conn.close()
PY

echo
echo "===== INSPECTION COMPLETE ====="
