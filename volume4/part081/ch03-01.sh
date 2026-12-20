# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 3: Checking in Production
# Section: 3.1 The Production DB
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. PRODUCTION DATABASE FILE STATUS ====="
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== 2. EXECUTION RECORDS SCHEMA (READ ONLY) ====="
venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

try:
    row = conn.execute("""
        SELECT sql
        FROM sqlite_master
        WHERE type='table' AND name='execution_records'
    """).fetchone()

    if row is None:
        print("EXECUTION_RECORDS_TABLE=MISSING")
    else:
        print("EXECUTION_RECORDS_TABLE=EXISTS")
        print("TABLE_DDL:")
        print(row[0])

        print("COLUMNS:")
        for column in conn.execute("PRAGMA table_info(execution_records)"):
            print(
                f"name={column[1]} type={column[2]} "
                f"notnull={column[3]} default={column[4]} pk={column[5]}"
            )

    print("FOREIGN_KEY_DEFINITIONS:")
    for fk in conn.execute("PRAGMA foreign_key_list(execution_records)"):
        print(fk)

    print("INTEGRITY_CHECK:")
    print(conn.execute("PRAGMA integrity_check").fetchone()[0])
finally:
    conn.close()
PY

echo
echo "===== 3. SERVICE STATUS (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "===== 4. RESULT ====="
echo "READ_ONLY_INSPECTION_COMPLETE"
