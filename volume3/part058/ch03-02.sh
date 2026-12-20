# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 3: Checking Scope Types
# Section: 3.2 Reproducing It
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: MALFORMED TOKEN SCOPE ISOLATED TEST ====="

./venv/bin/python - <<'PY'
import hashlib
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH

with tempfile.TemporaryDirectory(prefix="aidm-scope-test-", dir="/root") as tmp:
    test_db = Path(tmp) / "isolated.db"
    tokens.DB_PATH = test_db

    tokens.initialize_api_token_store()

    token_id = "a" * 32
    secret = "isolated-dummy-secret"
    plaintext = token_id + "." + secret
    secret_hash = hashlib.sha256(secret.encode()).hexdigest()

    expiry = (datetime.now(timezone.utc) + timedelta(days=1)).isoformat()

    cases = [
        ("VALID_STRING_SCOPES", '["read","analyze"]'),
        ("UNKNOWN_STRING_SCOPE", '["read","admin"]'),
        ("DICT_SCOPE", '[{"scope":"read"}]'),
        ("LIST_SCOPE", '[["read"]]'),
        ("NON_LIST_SCOPE", '{"scope":"read"}'),
        ("INVALID_JSON", '{invalid'),
    ]

    results = []

    try:
        for index, (name, scopes_json) in enumerate(cases):
            current_id = format(index + 1, "032x")
            current_token = current_id + "." + secret

            with sqlite3.connect(test_db) as conn:
                conn.execute(
                    """
                    INSERT INTO api_tokens
                    (token_id, secret_hash, name, scopes, created_at, expires_at)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    (
                        current_id,
                        secret_hash,
                        "isolated-test",
                        scopes_json,
                        datetime.now(timezone.utc).isoformat(),
                        expiry,
                    ),
                )

            try:
                result = tokens.verify_token(current_token, "read")
                outcome = f"RETURNED_{result}"
            except Exception as exc:
                outcome = "EXCEPTION_" + type(exc).__name__

            print(f"{name}={outcome}")
            results.append((name, outcome))

        print()
        print("UNHASHABLE_SCOPE_EXCEPTION=" + (
            "DETECTED"
            if any(
                outcome == "EXCEPTION_TypeError"
                for _, outcome in results
            )
            else "NOT_DETECTED"
        ))

    finally:
        tokens.DB_PATH = original_db_path

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
