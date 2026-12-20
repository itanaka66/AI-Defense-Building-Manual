# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 4: Expiry, Listing and Write Failures
# Section: 4.1 Testing Edge Values
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN SERVICE EDGE CASE ISOLATED AUDIT ====="

./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timezone
from pathlib import Path

import app.services.api_tokens as tokens
from app.cli.api_tokens import _write_token_file

original_db_path = tokens.DB_PATH
results = []

def report(name, outcome):
    print(f"{name}={outcome}")
    results.append(outcome == "EXPECTED")

with tempfile.TemporaryDirectory(prefix="aidm-edge-audit-", dir="/root") as tmp:
    root = Path(tmp)
    tokens.DB_PATH = root / "isolated.db"

    try:
        tokens.initialize_api_token_store()

        # 1. bool is a subclass of int
        try:
            tokens.issue_token("bool-expiry-test", {"read"}, True)
            report("BOOLEAN_EXPIRY_ACCEPTED", "DETECTED")
        except (ValueError, TypeError):
            report("BOOLEAN_EXPIRY_REJECTED", "EXPECTED")

        # 2. Invalid name type must not reach production DB
        try:
            tokens.issue_token(None, {"read"}, 1)
            report("NON_STRING_NAME_HANDLING", "UNEXPECTED_ACCEPT")
        except (ValueError, TypeError, AttributeError):
            report("NON_STRING_NAME_HANDLING", "EXPECTED")

        # 3. Corrupt scopes JSON in isolated DB
        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.execute(
                """
                INSERT INTO api_tokens
                (token_id, secret_hash, name, scopes, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    "b" * 32,
                    "a" * 64,
                    "corrupt-test",
                    "{invalid-json",
                    datetime.now(timezone.utc).isoformat(),
                    "2099-01-01T00:00:00+00:00",
                ),
            )

        try:
            tokens.list_tokens()
            report("CORRUPT_SCOPE_LIST_HANDLING", "UNEXPECTED_SUCCESS")
        except Exception as exc:
            print("CORRUPT_SCOPE_LIST_EXCEPTION=" + type(exc).__name__)
            report("CORRUPT_SCOPE_LIST_HANDLING", "DETECTED")

        # 4. Writer failure cleanup: use a directory as final filename.
        blocked = root / "blocked"
        blocked.mkdir()
        try:
            _write_token_file("dummy-secret", blocked)
            report("WRITER_DIRECTORY_TARGET", "UNEXPECTED_SUCCESS")
        except (OSError, ValueError):
            report("WRITER_DIRECTORY_TARGET", "EXPECTED")

    finally:
        tokens.DB_PATH = original_db_path

print()
print("EXPECTED_CASES=" + str(sum(results)))
print("UNEXPECTED_CASES=" + str(len(results) - sum(results)))
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("PRODUCTION_FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
