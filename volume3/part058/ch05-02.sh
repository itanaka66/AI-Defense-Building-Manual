# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 5: Whole Tests and the Final Check
# Section: 5.1 Token Lifecycle Tests (17 Cases)
# Run on: VM 230
# Script 2 of chapter 5 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED TOKEN LIFECYCLE REGRESSION TEST ====="

./venv/bin/python - <<'PY'
import hashlib
import sqlite3
import tempfile
from datetime import datetime, timezone, timedelta
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-lifecycle-", dir="/root") as tmp:
    tokens.DB_PATH = Path(tmp) / "isolated.db"

    try:
        tokens.initialize_api_token_store()

        token_id, plaintext = tokens.issue_token(
            "isolated-lifecycle-test", {"read"}, 90
        )

        check("TOKEN_ID_FORMAT", len(token_id) == 32)
        check("PLAINTEXT_NOT_EMPTY", isinstance(plaintext, str) and "." in plaintext)

        secret = plaintext.partition(".")[2]
        expected_hash = hashlib.sha256(secret.encode("ascii")).hexdigest()

        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.row_factory = sqlite3.Row
            row = conn.execute(
                "SELECT secret_hash, scopes, last_used_at, revoked_at "
                "FROM api_tokens WHERE token_id = ?",
                (token_id,),
            ).fetchone()

        check("HASH_ONLY_STORED", row["secret_hash"] == expected_hash)
        check("PLAINTEXT_NOT_STORED", plaintext not in row["secret_hash"])
        check("READ_SCOPE_STORED", row["scopes"] == '["read"]')

        check("VALID_READ_TOKEN_ACCEPTED", tokens.verify_token(plaintext, "read"))

        with sqlite3.connect(tokens.DB_PATH) as conn:
            last_used = conn.execute(
                "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
                (token_id,),
            ).fetchone()[0]

        check("LAST_USED_UPDATED", last_used is not None)

        try:
            tokens.verify_token(plaintext, "analyze")
            scope_denied = False
        except PermissionError:
            scope_denied = True

        check("MISSING_SCOPE_DENIED", scope_denied)
        check("WRONG_SECRET_REJECTED", not tokens.verify_token(
            token_id + ".wrong-secret", "read"
        ))
        check("MALFORMED_TOKEN_REJECTED", not tokens.verify_token(
            "malformed", "read"
        ))
        check("UNKNOWN_TOKEN_REJECTED", not tokens.verify_token(
            "f" * 32 + ".unknown-secret", "read"
        ))

        check("FIRST_REVOCATION_SUCCEEDS", tokens.revoke_token(token_id))
        check("SECOND_REVOCATION_NO_CHANGE", not tokens.revoke_token(token_id))
        check("REVOKED_TOKEN_REJECTED", not tokens.verify_token(plaintext, "read"))

        listed = tokens.list_tokens()
        item = next((x for x in listed if x["token_id"] == token_id), None)

        check("REVOKED_STATE_LISTED", item is not None and item["revoked_at"] is not None)
        check(
            "LIST_EXCLUDES_SECRET_FIELDS",
            item is not None and "secret_hash" not in item and "token" not in item,
        )

        # Expiry boundary: force expiry into the past in the isolated DB.
        expired_id, expired_plaintext = tokens.issue_token(
            "isolated-expiry-test", {"read"}, 1
        )
        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.execute(
                "UPDATE api_tokens SET expires_at = ? WHERE token_id = ?",
                ((datetime.now(timezone.utc) - timedelta(seconds=1)).isoformat(),
                 expired_id),
            )

        check("EXPIRED_TOKEN_REJECTED", not tokens.verify_token(
            expired_plaintext, "read"
        ))

    finally:
        tokens.DB_PATH = original_db_path

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("LIVE_API_REQUESTS=NO")
print("SERVICE_RESTARTED=NO")
PY
