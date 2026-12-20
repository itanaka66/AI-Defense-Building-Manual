# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 2: The Production Tokens
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production API token DB schema and row count
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

try:
    columns = {
        row[1]
        for row in conn.execute("PRAGMA table_info(api_tokens)")
    }

    print("PRINCIPAL_COLUMN_EXISTS:", "principal_id" in columns)

    if "principal_id" in columns:
        rows = conn.execute("""
            SELECT
                COUNT(*) AS total,
                SUM(CASE WHEN principal_id IS NULL THEN 1 ELSE 0 END)
                    AS unassigned
            FROM api_tokens
        """).fetchone()
    else:
        rows = conn.execute(
            "SELECT COUNT(*) FROM api_tokens"
        ).fetchone()

    print("TOKEN_COUNTS:", rows)
finally:
    conn.close()
PY
