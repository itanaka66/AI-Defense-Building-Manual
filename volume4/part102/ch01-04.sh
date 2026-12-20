# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 1: The verify Scope and Authentication
# Section: 1.3 Authentication Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow authentication module
# Purpose: prepare an audit log table in a temporary DB and test authentication
# Changes: temporary DB in /tmp only. Production and shadow DBs are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import tempfile
import sqlite3
from pathlib import Path

from fastapi import HTTPException
from app.services import api_tokens
from app.core.api_auth import require_verifier

with tempfile.TemporaryDirectory(prefix="aidm-verify-auth-") as tmp:
    db_path = Path(tmp) / "tokens.db"
    api_tokens.DB_PATH = db_path
    api_tokens.initialize_api_token_store()

    with sqlite3.connect(db_path) as conn:
        conn.execute("""
            CREATE TABLE IF NOT EXISTS audit_logs (
                audit_id TEXT PRIMARY KEY,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT
            )
        """)

    verify_id, verify_token = api_tokens.issue_token(
        "verification-test", {"verify"}, 1
    )
    _, read_token = api_tokens.issue_token(
        "read-only-test", {"read"}, 1
    )

    dependency = require_verifier()

    assert dependency(f"Bearer {verify_token}") == verify_id
    print("VERIFY_SCOPE_ACCEPTED: PASS")

    for label, authorization, expected in [
        ("READ_ONLY_REJECTED", f"Bearer {read_token}", 403),
        ("INVALID_TOKEN_REJECTED", "Bearer invalid.token", 401),
        ("MISSING_TOKEN_REJECTED", None, 401),
    ]:
        try:
            dependency(authorization)
        except HTTPException as exc:
            assert exc.status_code == expected, (label, exc.status_code)
            print(f"{label}: PASS")
        else:
            raise AssertionError(f"{label}: token unexpectedly accepted")

print("AUTH_TESTS_COMPLETE")
PY
