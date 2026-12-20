# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 2: The Production Tokens
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check non-sensitive metadata of the production tokens
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import json

db = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
conn.row_factory = sqlite3.Row

try:
    rows = conn.execute("""
        SELECT name, scopes, created_at, expires_at,
               revoked_at, last_used_at
        FROM api_tokens
        ORDER BY created_at
    """).fetchall()

    for index, row in enumerate(rows, 1):
        try:
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            scopes = "INVALID"

        print({
            "index": index,
            "name": row["name"],
            "scopes": scopes,
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked": row["revoked_at"] is not None,
            "last_used": row["last_used_at"],
        })
finally:
    conn.close()
PY
