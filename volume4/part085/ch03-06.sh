# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 3: Adding /ready
# Section: 3.4 Checking the Production DB
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
conn = sqlite3.connect(
    f"{path.resolve().as_uri()}?mode=ro",
    uri=True,
    timeout=3,
)
conn.execute("PRAGMA query_only = ON")

tables = [
    row[0] for row in conn.execute(
        "SELECT name FROM sqlite_master "
        "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
    )
]

print("===== READ-ONLY DATABASE STATUS =====")
for table in tables:
    count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
    print(f"{table}: {count} rows")

print(f"TOTAL_TABLES: {len(tables)}")
conn.close()
PY
