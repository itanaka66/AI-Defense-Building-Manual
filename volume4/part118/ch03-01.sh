# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 3: Trying It in the Same Form as Production
# Section: 3.1 Migration
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the shadow migration of the old API token DB with a temporary DB
# Changes: yes (temporary test DB only. The production and shadow main DBs are not changed)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens

with tempfile.TemporaryDirectory(prefix="token-migration-") as tmp:
    db = Path(tmp) / "legacy.db"
    conn = sqlite3.connect(db)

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

    rows = [
        ("a" * 32, "1" * 64, "client", '["analyze","read"]',
         "2026-11-23T00:00:00+00:00", "2026-12-23T00:00:00+00:00",
         None, "2026-11-23T01:00:00+00:00"),
        ("b" * 32, "2" * 64, "approval", '["approve"]',
         "2026-11-27T00:00:00+00:00", "2027-02-25T00:00:00+00:00",
         None, None),
        ("c" * 32, "3" * 64, "revoked-test", '["analyze"]',
         "2026-11-27T00:00:00+00:00", "2026-11-28T00:00:00+00:00",
         "2026-11-28T00:00:00+00:00", None),
    ]

    conn.executemany(
        "INSERT INTO api_tokens VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        rows,
    )
    conn.commit()
    conn.close()

    with patch.object(api_tokens, "DB_PATH", db):
        api_tokens.initialize_api_token_store()
        api_tokens.initialize_api_token_store()

    conn = sqlite3.connect(db)
    actual = conn.execute("""
        SELECT token_id, secret_hash, name, scopes, created_at,
               expires_at, revoked_at, last_used_at, principal_id
        FROM api_tokens ORDER BY token_id
    """).fetchall()

    print("COLUMN_ADDED:", "principal_id" in {
        row[1] for row in conn.execute("PRAGMA table_info(api_tokens)")
    })
    print("ROW_COUNT:", len(actual))
    print("LEGACY_FIELDS_PRESERVED:", all(
        tuple(row[:8]) == expected
        for row, expected in zip(actual, sorted(rows))
    ))
    print("ALL_PRINCIPALS_NULL:", all(row[8] is None for row in actual))
    print("REINITIALIZATION_OK:", len(actual) == 3)
    conn.close()
PY
