# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 3: Trying It in the Same Form as Production
# Section: 3.3 A Token with a Principal ID
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-verify identity authentication for a token with an assigned principal
# Changes: yes (temporary test DB only. The production and shadow main DBs are not changed)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens

with tempfile.TemporaryDirectory(prefix="identity-assigned-") as tmp:
    db = Path(tmp) / "test.db"

    conn = sqlite3.connect(db)
    conn.execute("""
        CREATE TABLE audit_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            occurred_at TEXT NOT NULL,
            actor TEXT NOT NULL,
            action TEXT NOT NULL,
            target_type TEXT NOT NULL,
            target_id TEXT NOT NULL
        )
    """)
    conn.commit()
    conn.close()

    with patch.object(api_tokens, "DB_PATH", db):
        api_tokens.initialize_api_token_store()
        token_id, token = api_tokens.issue_token(
            name="identity-test",
            scopes={"analyze"},
            expires_in_days=30,
            principal_id="test-analysis-principal",
        )

        identity = api_tokens.authenticate_token(token, "analyze")

    conn = sqlite3.connect(db)
    last_used = conn.execute(
        "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
        (token_id,),
    ).fetchone()[0]
    conn.close()

    print(
        "IDENTITY_MATCH:",
        identity == {
            "token_id": token_id,
            "principal_id": "test-analysis-principal",
        },
    )
    print("LAST_USED_UPDATED:", last_used is not None)
PY
