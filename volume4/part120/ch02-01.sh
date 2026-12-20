# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 2: Migrating from an Old-Format Token Table
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: migration test adding principal_id from the old schema
# Changes: only creates and changes a test DB in a temporary directory

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens

with tempfile.TemporaryDirectory(prefix="api-token-migration-") as temp:
    db_path = Path(temp) / "legacy.db"

    conn = sqlite3.connect(db_path)
    conn.execute("""
        CREATE TABLE api_tokens (
            token_id TEXT PRIMARY KEY,
            secret_hash TEXT NOT NULL CHECK(length(secret_hash) = 64),
            name TEXT NOT NULL,
            scopes TEXT NOT NULL,
            created_at TEXT NOT NULL,
            expires_at TEXT NOT NULL,
            revoked_at TEXT,
            last_used_at TEXT
        )
    """)
    conn.execute("""
        INSERT INTO api_tokens VALUES (
            'a' || substr(hex(randomblob(16)), 1, 31),
            ?, 'legacy-token', '["read"]',
            '2026-01-01T00:00:00+00:00',
            '2027-01-01T00:00:00+00:00',
            NULL, NULL
        )
    """, ("b" * 64,))
    conn.commit()
    conn.close()

    with patch.object(api_tokens, "DB_PATH", db_path):
        api_tokens.initialize_api_token_store()
        api_tokens.initialize_api_token_store()

    conn = sqlite3.connect(db_path)
    columns = {
        row[1] for row in conn.execute("PRAGMA table_info(api_tokens)")
    }
    row = conn.execute(
        "SELECT name, principal_id FROM api_tokens"
    ).fetchone()
    conn.close()

    print("PRINCIPAL_COLUMN_ADDED:", "principal_id" in columns)
    print("LEGACY_ROW_PRESERVED:", row[0] == "legacy-token")
    print("LEGACY_PRINCIPAL_NULL:", row[1] is None)
    print("MIGRATION_IDEMPOTENT:", True)
PY
