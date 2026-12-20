# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 3: File Saving in the CLI
# Section: 3.3 Revocation When Saving Fails
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify token revocation on save failure with a temporary DB including the audit table
# Changes: only a temporary DB in a TemporaryDirectory is changed

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens

with tempfile.TemporaryDirectory(prefix="aidm-revoke-test-", dir="/root") as tmp:
    db = Path(tmp) / "tokens.db"

    with patch.object(api_tokens, "DB_PATH", db):
        conn = sqlite3.connect(db)
        conn.execute("""
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            )
        """)
        conn.commit()
        conn.close()

        api_tokens.initialize_api_token_store()

        token_id, plaintext = api_tokens.issue_token(
            "cli-failure-test",
            {"execute"},
            30,
            actor="uid:0",
            principal_id="test-operator",
        )

        try:
            raise OSError("simulated file write failure")
        except Exception:
            changed = api_tokens.revoke_token(token_id, actor="uid:0")

        conn = sqlite3.connect(db)
        row = conn.execute(
            "SELECT revoked_at, secret_hash FROM api_tokens WHERE token_id = ?",
            (token_id,),
        ).fetchone()
        conn.close()

        authenticated = api_tokens.authenticate_token(plaintext, "execute")

        print("TOKEN_REVOKED:", row[0] is not None)
        print("REVOCATION_CHANGED_RECORD:", changed)
        print("SECRET_HASH_RETAINED:", len(row[1]) == 64)
        print("AUTHENTICATION_AFTER_REVOKE:", authenticated is not None)

        assert row[0] is not None
        assert changed
        assert len(row[1]) == 64
        assert authenticated is None
PY
