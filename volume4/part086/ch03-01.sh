# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.1 Investigating the Cause
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DATABASE PATH PERMISSIONS ====="
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== DATABASE FILE METADATA ====="
stat -c '%A %U:%G %s bytes %n' \
  /opt/ai-defense-manager/data \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== READINESS AS ROOT ====="
./venv/bin/python - <<'PY'
from app.services.readiness import check_database_readiness
print("ROOT_READINESS:", check_database_readiness())
PY

echo
echo "===== READINESS AS AI-DEFENSE USER ====="
sudo -u ai-defense /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.readiness import check_database_readiness
print("SERVICE_USER_READINESS:", check_database_readiness())
PY

echo
echo "===== SQLITE READ-ONLY ACCESS AS AI-DEFENSE ====="
sudo -u ai-defense /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.analysis_history import DB_PATH

uri = DB_PATH.resolve().as_uri() + "?mode=ro"
try:
    conn = sqlite3.connect(uri, uri=True, timeout=2.0)
    conn.execute("PRAGMA query_only=ON")
    names = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    print("SQLITE_READ_ONLY_ACCESS: OK")
    print("REQUIRED_TABLES_PRESENT:", len(names))
    conn.close()
except Exception as exc:
    print("SQLITE_READ_ONLY_ACCESS: FAILED")
    print("ERROR_TYPE:", type(exc).__name__)
PY

echo
echo "===== READINESS SOURCE ====="
sed -n '1,100p' app/services/readiness.py
