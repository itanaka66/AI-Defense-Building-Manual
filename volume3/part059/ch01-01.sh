# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 1: Creating the Table in the Production DB
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: PRODUCTION API TOKEN SCHEMA INITIALIZATION ====="

./venv/bin/python - <<'PY'
import sqlite3

from app.services import api_tokens

db_path = api_tokens.DB_PATH
print("DATABASE_PATH=", db_path)

# Run only the approved initialization function
api_tokens.initialize_api_token_store()
print("SCHEMA_INITIALIZATION=COMPLETED")

# Only check that the schema exists
with sqlite3.connect(db_path) as conn:
    conn.row_factory = sqlite3.Row

    table = conn.execute(
        """
        SELECT name, sql
        FROM sqlite_master
        WHERE type = 'table' AND name = 'api_tokens'
        """
    ).fetchone()

    index = conn.execute(
        """
        SELECT name, sql
        FROM sqlite_master
        WHERE type = 'index' AND name = 'idx_api_tokens_expires_at'
        """
    ).fetchone()

    columns = conn.execute(
        "PRAGMA table_info(api_tokens)"
    ).fetchall() if table else []

print("API_TOKENS_TABLE_EXISTS=", table is not None)
print("EXPIRY_INDEX_EXISTS=", index is not None)
print("COLUMN_NAMES=", ",".join(row["name"] for row in columns))

if not table or not index:
    raise SystemExit("SCHEMA_VERIFICATION=FAIL")

print("SCHEMA_VERIFICATION=PASS")
print("TOKEN_ISSUED=NO")
print("TOKEN_REVOKED=NO")
print("SERVICE_RESTARTED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY
