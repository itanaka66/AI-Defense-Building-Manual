# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.1 Investigating the Cause
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== SQLITE VERSION ====="
./venv/bin/python -c 'import sqlite3; print(sqlite3.sqlite_version)'

echo
echo "===== SQLITE JOURNAL MODE ====="
./venv/bin/python - <<'PY'
import sqlite3
from app.services.analysis_history import DB_PATH

uri = DB_PATH.resolve().as_uri() + "?mode=ro"
conn = sqlite3.connect(uri, uri=True, timeout=2.0)
try:
    print("JOURNAL_MODE:", conn.execute("PRAGMA journal_mode").fetchone()[0])
    print("QUERY_ONLY:", conn.execute("PRAGMA query_only").fetchone()[0])
finally:
    conn.close()
PY

echo
echo "===== DATABASE AND WAL SIDECAR FILES ====="
find /opt/ai-defense-manager/data -maxdepth 1 \
  -type f -name 'ai-defense.db*' \
  -printf '%f size=%s mode=%m owner=%u:%g\n' | sort

echo
echo "===== DIRECTORY ACCESS ====="
sudo -u ai-defense test -r /opt/ai-defense-manager/data \
  && echo "DIRECTORY_READ=YES" || echo "DIRECTORY_READ=NO"
sudo -u ai-defense test -w /opt/ai-defense-manager/data \
  && echo "DIRECTORY_WRITE=YES" || echo "DIRECTORY_WRITE=NO"

echo
echo "===== SQLITE WAL INSPECTION COMPLETE ====="
