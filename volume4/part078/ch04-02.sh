# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 4: Adding the Execution Record Table to the Production DB
# Section: 4.2 Taking a Backup and Adding the Table
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. BACKUP AND VERIFY ====="
python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

source = Path("/opt/ai-defense-manager/data/ai-defense.db")
backup = Path(
    "/root/ai-defense-manager-backups/"
    "ai-defense-pre-execution-records-20261127.db"
)

if not source.is_file():
    raise SystemExit("ABORT: production database missing")
if backup.exists():
    raise SystemExit("ABORT: backup destination already exists")

os.umask(0o077)
backup.parent.mkdir(mode=0o700, parents=True, exist_ok=True)

src = sqlite3.connect(f"file:{source}?mode=ro", uri=True)
dst = sqlite3.connect(str(backup))
try:
    src.backup(dst)
    result = dst.execute("PRAGMA integrity_check").fetchone()[0]
    if result != "ok":
        raise RuntimeError("Backup integrity check failed")
finally:
    dst.close()
    src.close()

os.chmod(backup, 0o600)
print("BACKUP=SUCCESS")
print("BACKUP_INTEGRITY=PASS")
print(f"BACKUP_SIZE={backup.stat().st_size}")
PY

BACKUP_EXIT=$?
if [ "$BACKUP_EXIT" -ne 0 ]; then
  echo "MIGRATION=NOT_STARTED"
  exit "$BACKUP_EXIT"
fi

echo
echo "===== 2. CREATE EXECUTION TABLE ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.execution_gateway import EXECUTION_SCHEMA

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
conn = sqlite3.connect(path)
try:
    conn.execute("PRAGMA foreign_keys = ON")
    existing = conn.execute(
        "SELECT name FROM sqlite_master "
        "WHERE type='table' AND name='execution_records'"
    ).fetchone()
    if existing:
        raise RuntimeError("execution_records already exists; aborting")

    conn.execute("BEGIN IMMEDIATE")
    conn.execute(EXECUTION_SCHEMA)
    conn.commit()

    columns = conn.execute(
        'PRAGMA table_info("execution_records")'
    ).fetchall()
    if not columns:
        raise RuntimeError("Table creation verification failed")

    print("MIGRATION=APPLIED")
    print("COLUMNS=" + ",".join(row[1] for row in columns))
except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY

MIGRATION_EXIT=$?
if [ "$MIGRATION_EXIT" -ne 0 ]; then
  echo "MIGRATION=FAILED"
  exit "$MIGRATION_EXIT"
fi

echo
echo "===== 3. READ-ONLY INTEGRITY AND SERVICE CHECK ====="
python3 - <<'PY'
import sqlite3

p = "/opt/ai-defense-manager/data/ai-defense.db"
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
print("INTEGRITY_CHECK=" + c.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_CHECK=" + str(c.execute("PRAGMA foreign_key_check").fetchall()))
rows = c.execute('PRAGMA table_info("execution_records")').fetchall()
print("EXECUTION_RECORDS_COLUMNS=" + str(len(rows)))
c.close()
PY

systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
