# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.3 Copying the DB
# Run on: VM 230
# Script 4 of chapter 2 in this part

set -e

BACKUP=/var/backups/ai-defense-manager/daily/ai-defense-20261127T213153Z.db
SHADOW=/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db

test -f "$BACKUP"
test ! -e "$SHADOW"

install -o ai-defense -g ai-defense -m 0600 "$BACKUP" "$SHADOW"

echo "===== SHADOW DATABASE METADATA ====="
stat -c 'PATH=%n SIZE=%s OWNER=%U:%G MODE=%a' "$SHADOW"

echo
echo "===== SHADOW DATABASE VALIDATION ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$SHADOW" <<'PY'
import sqlite3
import sys

path = sys.argv[1]
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
try:
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
    tables = [
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master "
            "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
        )
    ]
    print("TABLE_COUNT:", len(tables))
    for table in tables:
        count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
        print(f"ROWS_{table}: {count}")
finally:
    conn.close()
PY
