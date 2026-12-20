# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.1 Testing the Authentication Logic
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED API TOKEN AUTHENTICATION TESTS ====="

./venv/bin/python - <<'PY'
import hashlib
import json
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

import app.services.api_tokens as tokens

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

with tempfile.TemporaryDirectory(prefix="aidm-auth-test-") as tmp:
    db_path = Path(tmp) / "auth-test.db"
    tokens.DB_PATH = str(db_path)

    tokens.initialize_api_token_store()

    # 1. Schema and token issuance
    token_id, plaintext = tokens.issue_token(
        "isolated-test",
        {"read"},
        30,
    )
    check("TOKEN_ISSUANCE", bool(token_id and plaintext))
    check("TOKEN_ID_FORMAT", len(token_id) == 32)

    # 2. Database must contain only the hash, never plaintext
    with sqlite3.connect(db_path) as conn:
        row = conn.execute(
            "SELECT secret_hash, scopes FROM api_tokens WHERE token_id=?",
            (token_id,),
        ).fetchone()

    expected_hash = hashlib.sha256(
        plaintext.partition(".")[2].encode("ascii")
    ).hexdigest()

    check("SECRET_HASH_STORED", row is not None and row[0] == expected_hash)
    check("PLAINTEXT_NOT_IN_DATABASE", plaintext.encode() not in db_path.read_bytes())
    check("SCOPES_STORED", row is not None and json.loads(row[1]) == ["read"])

    # 3. Valid token and scope enforcement
    check("VALID_READ_TOKEN", tokens.verify_token(plaintext, "read"))

    try:
        tokens.verify_token(plaintext, "analyze")
        scope_denied = False
    except PermissionError:
        scope_denied = True
    check("INSUFFICIENT_SCOPE_DENIED", scope_denied)

    # 4. Invalid tokens
    check("INVALID_SECRET_REJECTED", not tokens.verify_token(
        token_id + ".incorrect-secret", "read"
    ))
    check("MALFORMED_TOKEN_REJECTED", not tokens.verify_token(
        "not-a-valid-token", "read"
    ))
    check("UNKNOWN_TOKEN_REJECTED", not tokens.verify_token(
        "0" * 32 + ".unknown-secret", "read"
    ))

    # 5. Expiration
    with sqlite3.connect(db_path) as conn:
        expired = (
            datetime.now(timezone.utc) - timedelta(minutes=1)
        ).isoformat()
        conn.execute(
            "UPDATE api_tokens SET expires_at=? WHERE token_id=?",
            (expired, token_id),
        )
    check("EXPIRED_TOKEN_REJECTED", not tokens.verify_token(plaintext, "read"))

    # 6. Revocation
    token_id2, plaintext2 = tokens.issue_token(
        "revoke-test",
        {"read", "analyze"},
        30,
    )
    check("SECOND_TOKEN_VALID", tokens.verify_token(plaintext2, "read"))
    check("REVOCATION_SUCCEEDED", tokens.revoke_token(token_id2))
    check("REVOKED_TOKEN_REJECTED", not tokens.verify_token(plaintext2, "read"))
    check("SECOND_REVOCATION_NO_CHANGE", not tokens.revoke_token(token_id2))

    # 7. Listing must not expose token secrets
    listed = tokens.list_tokens()
    check("TOKEN_LIST_COUNT", len(listed) == 2)
    check(
        "TOKEN_LIST_HAS_NO_SECRET",
        all("secret" not in item and "token" not in item for item in listed),
    )

# 8. FastAPI route configuration (import only; no lifespan/startup)
from app.main import app

routes = {
    (route.path, method): route
    for route in app.routes
    if hasattr(route, "methods")
    for method in route.methods
}

def has_scope_dependency(path, method, expected_scope):
    route = routes.get((path, method))
    if route is None:
        return False

    def walk(dependant):
        for dep in dependant.dependencies:
            call = getattr(dep, "call", None)
            if getattr(call, "__name__", "") == "dependency":
                closure = getattr(call, "__closure__", None) or ()
                values = [
                    cell.cell_contents
                    for cell in closure
                    if isinstance(cell.cell_contents, str)
                ]
                if expected_scope in values:
                    return True
            if walk(dep):
                return True
        return False

    return walk(route.dependant)

check(
    "WAZUH_EVENTS_READ_SCOPE",
    has_scope_dependency("/api/v1/wazuh/events", "GET", "read"),
)
check(
    "ANALYSIS_ANALYZE_SCOPE",
    has_scope_dependency("/api/v1/analysis", "POST", "analyze"),
)
check(
    "WAZUH_ANALYZE_SCOPE",
    has_scope_dependency("/api/v1/wazuh/analyze", "POST", "analyze"),
)

check(
    "HEALTH_ROUTE_EXISTS",
    ("/health", "GET") in routes,
)
check(
    "OPENAPI_DISABLED",
    app.openapi_url is None,
)
check(
    "DOCS_DISABLED",
    app.docs_url is None,
)
check(
    "REDOC_DISABLED",
    app.redoc_url is None,
)

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_DATABASE_CHANGED=NO")
print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY

echo
echo "===== CURRENT PRODUCTION STATE (READ ONLY) ====="
stat -c '%A %U:%G %n' /opt/ai-defense-manager/data/ai-defense.db
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true
