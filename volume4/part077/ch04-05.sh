# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 4: Keeping Approval Reasons in the Audit Log
# Section: 4.4 Checking the Production DB
# Run on: VM 230
# Script 5 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE PATH CONFIGURATION ====="
grep -nE '^[[:space:]]*DB_PATH[[:space:]]*=' app/services/analysis_history.py

DB_PATH=$(
  ./venv/bin/python -c \
  'from app.services.analysis_history import DB_PATH; print(DB_PATH)'
) || exit 1

echo
echo "===== 2. DATABASE FILE METADATA ====="
if [ -f "$DB_PATH" ]; then
  stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes MTIME=%y' "$DB_PATH"
else
  echo "DATABASE_FILE_NOT_FOUND"
fi

echo
echo "===== 3. RELATED SQLITE FILE METADATA ====="
for suffix in -wal -shm; do
  if [ -e "${DB_PATH}${suffix}" ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes MTIME=%y' "${DB_PATH}${suffix}"
  else
    echo "NOT_PRESENT: ${DB_PATH}${suffix}"
  fi
done

echo
echo "===== 4. EXISTING BACKUP FILES (METADATA ONLY) ====="
DB_DIR=$(dirname "$DB_PATH")
find "$DB_DIR" -maxdepth 2 -type f \
  \( -iname '*backup*' -o -iname '*.bak' -o -iname '*.sqlite*' \) \
  -printf '%p | %u:%g | %m | %s bytes | %TY-%Tm-%Td %TH:%TM:%TS\n' \
  2>/dev/null | head -50

echo
echo "===== 5. AUDIT TABLE SCHEMA ONLY ====="
if [ -f "$DB_PATH" ]; then
  DB_PATH="$DB_PATH" ./venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path

path = Path(os.environ["DB_PATH"])
uri = path.resolve().as_uri() + "?mode=ro"
conn = sqlite3.connect(uri, uri=True)
try:
    rows = conn.execute("PRAGMA table_info(audit_logs)").fetchall()
    if not rows:
        print("AUDIT_TABLE_NOT_FOUND")
    else:
        for row in rows:
            print(
                f"COLUMN={row[1]} TYPE={row[2]} "
                f"NOTNULL={row[3]} PRIMARY_KEY={row[5]}"
            )
finally:
    conn.close()
PY
fi

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
