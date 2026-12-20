# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 1: Adding principal_id to api_tokens
# Section: 1.2 Applying It to the Shadow DB
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow DB only
# Purpose: verify adding principal_id and keeping existing tokens
# Changes: add 1 nullable column to api_tokens in the shadow DB

set -e
cd /var/tmp/ai-defense-manager-shadow

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services import api_tokens

expected = Path(
    "/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"
).resolve()
db_path = Path(api_tokens.DB_PATH).resolve()

if db_path != expected:
    raise SystemExit("UNEXPECTED_DB_PATH")

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row

before = [
    tuple(row)
    for row in conn.execute("""
        SELECT token_id, secret_hash, name, scopes,
               created_at, expires_at, revoked_at, last_used_at
        FROM api_tokens
        ORDER BY token_id
    """)
]
conn.close()

api_tokens.initialize_api_token_store()

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row

columns = {
    row["name"]: row
    for row in conn.execute("PRAGMA table_info(api_tokens)")
}
after = [
    tuple(row)
    for row in conn.execute("""
        SELECT token_id, secret_hash, name, scopes,
               created_at, expires_at, revoked_at, last_used_at
        FROM api_tokens
        ORDER BY token_id
    """)
]
principal_values = [
    row["principal_id"]
    for row in conn.execute(
        "SELECT principal_id FROM api_tokens"
    )
]

print("DB_PATH_MATCH =", db_path == expected)
print("PRINCIPAL_ID_COLUMN_EXISTS =", "principal_id" in columns)
print(
    "PRINCIPAL_ID_NULLABLE =",
    "principal_id" in columns and columns["principal_id"]["notnull"] == 0,
)
print("TOKEN_COUNT =", len(after))
print("EXISTING_TOKEN_DATA_UNCHANGED =", before == after)
print("ALL_EXISTING_PRINCIPALS_NULL =", all(v is None for v in principal_values))

conn.close()

if (
    "principal_id" not in columns
    or columns["principal_id"]["notnull"] != 0
    or before != after
    or not all(v is None for v in principal_values)
):
    raise SystemExit("MIGRATION_VALIDATION_FAILED")

print("MIGRATION_VALIDATION=PASS")
PY
