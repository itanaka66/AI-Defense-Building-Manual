# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check counts and schema of the production DB before migration
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

path = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)

tables = [
    "api_tokens",
    "execution_records",
    "audit_logs",
    "analysis_runs",
    "execution_verifications",
]

for table in tables:
    exists = conn.execute(
        "SELECT 1 FROM sqlite_master WHERE type=? AND name=?",
        ("table", table),
    ).fetchone()

    if exists is None:
        print(f"{table}: 不存在")
    else:
        count = conn.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]
        print(f"{table}: {count} rows")

for table in [
    "api_tokens",
    "execution_records",
    "audit_logs",
    "analysis_runs",
]:
    columns = [
        row[1]
        for row in conn.execute(f'PRAGMA table_info("{table}")')
    ]
    print(f"{table} columns: {columns}")

conn.close()
PY
