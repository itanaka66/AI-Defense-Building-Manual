# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 1: Migrating the Token Table
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify migration of the old API token schema and preservation of existing data
# Changes: none (only a temporary DB in a TemporaryDirectory is changed)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from app.services import api_tokens

with tempfile.TemporaryDirectory() as tmp:
    db = Path(tmp) / "legacy.db"
    conn = sqlite3.connect(db)
    conn.execute("""
        CREATE TABLE api_tokens (
            token_id TEXT PRIMARY KEY,
            secret_hash TEXT NOT NULL,
            name TEXT NOT NULL,
            scopes TEXT NOT NULL,
            created_at TEXT NOT NULL,
            expires_at TEXT NOT NULL,
            revoked_at TEXT,
            last_used_at TEXT
        )
    """)
    expected = (
        "a" * 32, "b" * 64, "legacy", '["read"]',
        "2026-01-01T00:00:00+00:00",
        "2027-01-01T00:00:00+00:00", None, None
    )
    conn.execute(
        "INSERT INTO api_tokens VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        expected,
    )
    conn.commit()
    conn.close()

    api_tokens.DB_PATH = db
    api_tokens.initialize_api_token_store()
    api_tokens.initialize_api_token_store()

    conn = sqlite3.connect(db)
    row = conn.execute("""
        SELECT token_id, secret_hash, name, scopes,
               created_at, expires_at, revoked_at, last_used_at,
               principal_id
        FROM api_tokens
    """).fetchone()
    columns = {
        item[1] for item in conn.execute("PRAGMA table_info(api_tokens)")
    }
    conn.close()

    print("LEGACY_ROW_PRESERVED:", row[:8] == expected)
    print("PRINCIPAL_ID_ADDED:", "principal_id" in columns)
    print("LEGACY_PRINCIPAL_IS_NULL:", row[8] is None)
    print("REINITIALIZATION_OK:", row is not None)

    assert row[:8] == expected
    assert "principal_id" in columns
    assert row[8] is None
PY
