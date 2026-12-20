# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 2: Refreshing the DB Backup
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== SQLITE INTEGRITY ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

paths = [
    Path("/opt/ai-defense-manager/data/ai-defense.db"),
    Path("/var/backups/ai-defense-manager/daily/ai-defense-20261127T202430Z.db"),
    Path("/var/backups/ai-defense-manager/daily/ai-defense-20261127T201901Z.db"),
]
for path in paths:
    print(f"\nDB: {path}")
    if not path.is_file():
        print("STATUS: MISSING")
        continue
    uri = path.resolve().as_uri() + "?mode=ro"
    try:
        with sqlite3.connect(uri, uri=True) as conn:
            print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
            tables = conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
            ).fetchall()
            print("TABLE_COUNT:", len(tables))
            print("TABLES:", ", ".join(row[0] for row in tables))
    except Exception as exc:
        print("ERROR:", type(exc).__name__, str(exc))
PY

echo
echo "===== BACKUP TIMER ====="
systemctl show ai-defense-db-backup.timer \
  -p ActiveState -p Unit -p OnCalendar -p LastTriggerUSec -p NextElapseUSecRealtime

echo
echo "===== BACKUP SERVICE EXECUTION CONFIG ====="
systemctl show ai-defense-db-backup.service \
  -p User -p Group -p ExecStart -p Type -p Result -p ExecMainStatus
