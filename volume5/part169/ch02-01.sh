# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 169 — Chapter 2: The DB Lookup Function
# Section: 2.1 Adding the Function
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall_authorization_db.py")
s = p.read_text()

assert "def lookup_authorization(" not in s
assert "import uuid" not in s

s = s.replace(
    "import time\n",
    "import time\nimport re\nimport uuid\n",
    1,
)

anchor = "\n\ndef register_authorization(payload, now=None):\n"
assert s.count(anchor) == 1

function = '''

def lookup_authorization(operation_id, request_digest):
    if os.geteuid() != 0:
        raise AuthorizationRegistrationError("root_required")

    if not isinstance(operation_id, str):
        raise AuthorizationRegistrationError("invalid_operation_id")
    try:
        parsed_id = uuid.UUID(operation_id)
    except (ValueError, AttributeError, TypeError):
        raise AuthorizationRegistrationError("invalid_operation_id")
    if str(parsed_id) != operation_id:
        raise AuthorizationRegistrationError("invalid_operation_id")

    if (
        not isinstance(request_digest, str)
        or re.fullmatch(r"[0-9a-f]{64}", request_digest) is None
    ):
        raise AuthorizationRegistrationError("invalid_request_digest")

    connection = sqlite3.connect(
        f"file:{DB_PATH}?mode=ro", uri=True,
        timeout=5, isolation_level=None
    )
    try:
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA query_only=ON")
        connection.execute("PRAGMA busy_timeout=5000")

        row = connection.execute(
            """
            SELECT operation_id, status, expires_at,
                   request_digest, authorization_jti
            FROM operations
            WHERE operation_id = ?
            """,
            (operation_id,),
        ).fetchone()

        if row is None or row["request_digest"] != request_digest:
            return None

        return {
            "operation_id": row["operation_id"],
            "status": row["status"],
            "expires_at": row["expires_at"],
            "request_digest": row["request_digest"],
            "authorization_jti": row["authorization_jti"],
        }
    finally:
        connection.close()
'''

s = s.replace(anchor, function + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: read-only lookup_authorization added")
PY
