# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 2: Refreshing the DB Backup
# Run on: VM 230
# Script 6 of chapter 2 in this part

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

paths = {
    "PRODUCTION": Path("/opt/ai-defense-manager/data/ai-defense.db"),
    "BACKUP": Path("/var/backups/ai-defense-manager/daily/ai-defense-20261127T213153Z.db"),
}

results = {}

for label, path in paths.items():
    con = sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)
    try:
        integrity = con.execute("PRAGMA integrity_check").fetchone()[0]
        tables = [
            row[0] for row in con.execute(
                "SELECT name FROM sqlite_master "
                "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
            )
        ]
        counts = {
            table: con.execute(
                f'SELECT COUNT(*) FROM "{table}"'
            ).fetchone()[0]
            for table in tables
        }
        results[label] = (integrity, tables, counts)
        print(f"===== {label} =====")
        print("INTEGRITY:", integrity)
        print("TABLE_COUNT:", len(tables))
        for table in tables:
            print(f"ROWS_{table}: {counts[table]}")
    finally:
        con.close()

print("===== COMPARISON =====")
print("TABLES_MATCH:", results["PRODUCTION"][1] == results["BACKUP"][1])
print("ROW_COUNTS_MATCH:", results["PRODUCTION"][2] == results["BACKUP"][2])
print("BOTH_INTEGRITY_OK:", all(r[0] == "ok" for r in results.values()))
PY
