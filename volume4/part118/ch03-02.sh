# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 3: Trying It in the Same Form as Production
# Section: 3.2 A Token Without a Principal ID
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: test identity authentication alone for a token without an assigned principal
# Changes: yes (temporary test DB only. The production and shadow main DBs are not changed)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import hashlib
import json
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens

with tempfile.TemporaryDirectory(prefix="identity-only-") as tmp:
    db = Path(tmp) / "test.db"
    token_id = "a" * 32
    secret = "identity-test-secret"
    token = f"{token_id}.{secret}"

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
    conn.execute("""
        INSERT INTO api_tokens VALUES (?, ?, ?, ?, ?, ?, NULL, NULL)
    """, (
        token_id,
        hashlib.sha256(secret.encode()).hexdigest(),
        "legacy-client",
        json.dumps(["analyze"]),
        "2026-11-29T00:00:00+00:00",
        "2027-12-31T00:00:00+00:00",
    ))
    conn.commit()
    conn.close()

    with patch.object(api_tokens, "DB_PATH", db):
        api_tokens.initialize_api_token_store()
        identity = api_tokens.authenticate_token(token, "analyze")

    conn = sqlite3.connect(db)
    last_used = conn.execute(
        "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
        (token_id,),
    ).fetchone()[0]
    conn.close()

    print("IDENTITY_AUTH_REJECTED:", identity is None)
    print("LAST_USED_UNCHANGED:", last_used is None)
PY
