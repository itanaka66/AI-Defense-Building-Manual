# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.3 Capacity and the Backup to Use
# Run on: VM 230
# Script 10 of chapter 1 in this part

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path(
    "/var/backups/ai-defense-manager/daily/"
    "ai-defense-20261127T213153Z.db"
)
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)

try:
    print("BACKUP_EXISTS:", path.is_file())
    print("BACKUP_SIZE:", path.stat().st_size)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])

    tables = [
        row[0]
        for row in conn.execute(
            "SELECT name FROM sqlite_master "
            "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
        )
    ]
    print("TABLE_COUNT:", len(tables))

    for table in tables:
        count = conn.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]
        print(f"ROWS_{table}: {count}")
finally:
    conn.close()
PY
