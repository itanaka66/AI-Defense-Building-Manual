# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 4: Expiry, Listing and Write Failures
# Section: 4.2 Fixing Expiry and Listing
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN EXPIRY AND LIST CORRUPTION HARDENING ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"
cp -a app/services/api_tokens.py "$BACKUP_DIR/api_tokens.py.before-edge-fix"
sha256sum app/services/api_tokens.py > "$BACKUP_DIR/SHA256.edge-before"
chmod 600 "$BACKUP_DIR/api_tokens.py.before-edge-fix" "$BACKUP_DIR/SHA256.edge-before"

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old_expiry = '''    if not isinstance(expires_in_days, int) or not 1 <= expires_in_days <= 365:
        raise ValueError("Expiry must be between 1 and 365 days")
'''

new_expiry = '''    if type(expires_in_days) is not int or not 1 <= expires_in_days <= 365:
        raise ValueError("Expiry must be between 1 and 365 days")
'''

old_list = '''    return [
        {
            "token_id": row["token_id"],
            "name": row["name"],
            "scopes": json.loads(row["scopes"]),
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked_at": row["revoked_at"],
            "last_used_at": row["last_used_at"],
        }
        for row in rows
    ]
'''

new_list = '''    result = []
    for row in rows:
        try:
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            scopes = []

        if (
            not isinstance(scopes, list)
            or not all(
                isinstance(scope, str) and scope in ALLOWED_SCOPES
                for scope in scopes
            )
        ):
            scopes = []

        result.append({
            "token_id": row["token_id"],
            "name": row["name"],
            "scopes": scopes,
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked_at": row["revoked_at"],
            "last_used_at": row["last_used_at"],
        })

    return result
'''

if source.count(old_expiry) != 1:
    raise SystemExit("PATCH_ABORTED: expiry block mismatch")
if source.count(old_list) != 1:
    raise SystemExit("PATCH_ABORTED: list block mismatch")

source = source.replace(old_expiry, new_expiry, 1)
source = source.replace(old_list, new_list, 1)
path.write_text(source)

print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/services/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Isolated regression tests ---"
./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timezone
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-edge-fixed-", dir="/root") as tmp:
    tokens.DB_PATH = Path(tmp) / "isolated.db"

    try:
        tokens.initialize_api_token_store()

        for value, expected in [
            (True, False),
            (False, False),
            (1, True),
            (90, True),
            (365, True),
            (0, False),
            (366, False),
        ]:
            try:
                tokens.issue_token("expiry-test", {"read"}, value)
                actual = True
            except (ValueError, TypeError):
                actual = False
            check(f"EXPIRY_{value!r}_ACCEPTANCE", actual is expected)

        with sqlite3.connect(tokens.DB_PATH) as conn:
            conn.execute(
                """
                INSERT INTO api_tokens
                (token_id, secret_hash, name, scopes, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    "c" * 32,
                    "b" * 64,
                    "corrupt-json",
                    "{invalid-json",
                    datetime.now(timezone.utc).isoformat(),
                    "2099-01-01T00:00:00+00:00",
                ),
            )
            conn.execute(
                """
                INSERT INTO api_tokens
                (token_id, secret_hash, name, scopes, created_at, expires_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (
                    "d" * 32,
                    "c" * 64,
                    "corrupt-type",
                    '[{"scope":"read"}]',
                    datetime.now(timezone.utc).isoformat(),
                    "2099-01-01T00:00:00+00:00",
                ),
            )

        items = tokens.list_tokens()
        by_id = {item["token_id"]: item for item in items}

        check(
            "CORRUPT_JSON_LIST_SAFE",
            by_id["c" * 32]["scopes"] == [],
        )
        check(
            "CORRUPT_SCOPE_TYPE_LIST_SAFE",
            by_id["d" * 32]["scopes"] == [],
        )
        check(
            "TOKEN_SECRET_NOT_INCLUDED",
            all("secret_hash" not in item for item in items),
        )

    finally:
        tokens.DB_PATH = original_db_path

print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Source hash ---"
sha256sum app/services/api_tokens.py
