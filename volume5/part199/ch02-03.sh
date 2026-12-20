# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 2: Building the Schema Check
# Section: 2.3 Creating a Candidate
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 - <<'PY'
import ast
import pathlib
import re

source = pathlib.Path("/usr/local/libexec/firewall_authorization_db.py")
candidate = pathlib.Path("/tmp/firewall_authorization_db.schema-candidate.py")
text = source.read_text()

marker = "def claim_execution(operation_id, request_digest, claim_id, lease_seconds=30, now=None):\n"
assert text.count(marker) == 1

helper = '''def _validate_execution_claims_schema(connection):
    """Fail closed if an existing execution_claims table lacks required constraints."""
    def invalid():
        raise AuthorizationRegistrationError("execution_claim_schema_invalid")

    rows = connection.execute("PRAGMA table_info(execution_claims)").fetchall()
    expected = {
        "operation_id": "TEXT",
        "claim_id": "TEXT",
        "request_digest": "TEXT",
        "claimed_at": "INTEGER",
        "lease_expires_at": "INTEGER",
    }
    columns = {row[1]: row for row in rows}
    if set(columns) != set(expected):
        invalid()
    for name, sql_type in expected.items():
        row = columns[name]
        if row[2].upper() != sql_type:
            invalid()
        if name == "operation_id":
            if row[5] != 1:
                invalid()
        elif row[3] != 1:
            invalid()

    indexes = connection.execute("PRAGMA index_list(execution_claims)").fetchall()
    unique_claim_id = False
    for index in indexes:
        if index[2] != 1 or index[4] != 0:
            continue
        index_name = index[1].replace('"', '""')
        info = connection.execute(
            'PRAGMA index_info("' + index_name + '")'
        ).fetchall()
        if [item[2] for item in info] == ["claim_id"]:
            unique_claim_id = True
            break
    if not unique_claim_id:
        invalid()

    foreign_keys = connection.execute(
        "PRAGMA foreign_key_list(execution_claims)"
    ).fetchall()
    if not any(
        row[2] == "operations"
        and row[3] == "operation_id"
        and row[4] == "operation_id"
        for row in foreign_keys
    ):
        invalid()

    ddl_row = connection.execute(
        "SELECT sql FROM sqlite_master WHERE type='table' AND name='execution_claims'"
    ).fetchone()
    if ddl_row is None or re.search(
        r"CHECK\\\\s*\\\\(\\\\s*lease_expires_at\\\\s*>\\\\s*claimed_at\\\\s*\\\\)",
        ddl_row[0],
        re.IGNORECASE,
    ) is None:
        invalid()


'''
text = text.replace(marker, helper + marker, 1)
call_marker = '''        connection.execute("""
            CREATE TABLE IF NOT EXISTS execution_claims (
                operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id),
                claim_id TEXT NOT NULL UNIQUE,
                request_digest TEXT NOT NULL,
                claimed_at INTEGER NOT NULL,
                lease_expires_at INTEGER NOT NULL,
                CHECK(lease_expires_at > claimed_at)
            )
        """)

'''
assert text.count(call_marker) == 1
text = text.replace(
    call_marker,
    call_marker + "        _validate_execution_claims_schema(connection)\n\n",
    1,
)
ast.parse(text)
candidate.write_text(text)
ast.parse(candidate.read_text())
print("CANDIDATE_CREATED", candidate)
print("AST_PARSE_PASS")
print("PRODUCTION_SOURCE_UNCHANGED")
PY
