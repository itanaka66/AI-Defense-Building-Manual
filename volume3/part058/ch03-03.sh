# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 3: Checking Scope Types
# Section: 3.3 Fixing
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN SCOPE TYPE VALIDATION PATCH ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"
cp -a app/services/api_tokens.py "$BACKUP_DIR/api_tokens.py.before-scope-fix"
sha256sum app/services/api_tokens.py > "$BACKUP_DIR/SHA256.scope-before"
chmod 600 "$BACKUP_DIR/api_tokens.py.before-scope-fix" "$BACKUP_DIR/SHA256.scope-before"

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

old = '''        if (
            not isinstance(scopes, list)
            or not all(scope in ALLOWED_SCOPES for scope in scopes)
        ):
            return False
'''

new = '''        if (
            not isinstance(scopes, list)
            or not all(
                isinstance(scope, str) and scope in ALLOWED_SCOPES
                for scope in scopes
            )
        ):
            return False
'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: expected source block not found exactly once")

path.write_text(source.replace(old, new, 1))
print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/services/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Isolated malformed-scope regression test ---"
./venv/bin/python - <<'PY'
import hashlib
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

import app.services.api_tokens as tokens

original_db_path = tokens.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-scope-fixed-", dir="/root") as tmp:
    test_db = Path(tmp) / "isolated.db"
    tokens.DB_PATH = test_db
    tokens.initialize_api_token_store()

    secret = "isolated-dummy-secret"
    secret_hash = hashlib.sha256(secret.encode()).hexdigest()
    expiry = (datetime.now(timezone.utc) + timedelta(days=1)).isoformat()

    cases = [
        ("VALID_STRING_SCOPES", '["read","analyze"]', True),
        ("UNKNOWN_STRING_SCOPE", '["read","admin"]', False),
        ("DICT_SCOPE", '[{"scope":"read"}]', False),
        ("LIST_SCOPE", '[["read"]]', False),
        ("NON_LIST_SCOPE", '{"scope":"read"}', False),
        ("INVALID_JSON", '{invalid', False),
    ]

    try:
        for index, (name, scopes_json, expected) in enumerate(cases):
            token_id = format(index + 1, "032x")
            with sqlite3.connect(test_db) as conn:
                conn.execute(
                    """
                    INSERT INTO api_tokens
                    (token_id, secret_hash, name, scopes, created_at, expires_at)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    (
                        token_id,
                        secret_hash,
                        "isolated-test",
                        scopes_json,
                        datetime.now(timezone.utc).isoformat(),
                        expiry,
                    ),
                )

            try:
                actual = tokens.verify_token(token_id + "." + secret, "read")
                check(name, actual is expected)
            except Exception as exc:
                print(f"{name}=FAIL EXCEPTION={type(exc).__name__}")
                results.append(False)
    finally:
        tokens.DB_PATH = original_db_path

print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Source hash ---"
sha256sum app/services/api_tokens.py
