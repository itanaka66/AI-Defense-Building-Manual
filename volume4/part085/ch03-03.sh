# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 3: Adding /ready
# Section: 3.1 How the DB Is Organized
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION TABLE SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== PRODUCTION DATABASE FILE ====="
if [ -f /opt/ai-defense-manager/data/ai-defense.db ]; then
  stat -c 'exists=%F owner=%U group=%G mode=%a size=%s bytes' \
    /opt/ai-defense-manager/data/ai-defense.db
else
  echo "DATABASE FILE NOT FOUND"
fi

echo
echo "===== SQLITE READ-ONLY TABLE INVENTORY ====="
./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
if not p.is_file():
    print("DATABASE_NOT_FOUND")
else:
    try:
        conn = sqlite3.connect(f"file:{p}?mode=ro", uri=True, timeout=3)
        rows = conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
        ).fetchall()
        print("\n".join(row[0] for row in rows))
        conn.close()
    except sqlite3.Error as exc:
        print(f"READ_ONLY_CHECK_FAILED: {type(exc).__name__}")
PY
