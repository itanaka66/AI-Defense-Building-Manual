# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 2: Building the Schema Check
# Section: 2.4 Testing the Candidate
# Run on: LXC401
# Script 5 of chapter 2 in this part

python3 - <<'PY'
import importlib.util
import pathlib
import sqlite3
import sys
import tempfile

sys.path.insert(0, "/usr/local/libexec")
path = pathlib.Path("/tmp/firewall_authorization_db.schema-candidate.py")
spec = importlib.util.spec_from_file_location("claim_schema_candidate", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

def test_schema(root, malformed):
    db = pathlib.Path(root) / "test.db"
    with sqlite3.connect(db) as conn:
        conn.execute("CREATE TABLE operations (operation_id TEXT PRIMARY KEY)")
        if malformed:
            conn.execute("""
                CREATE TABLE execution_claims (
                    operation_id TEXT,
                    claim_id TEXT,
                    request_digest TEXT,
                    claimed_at INTEGER,
                    lease_expires_at INTEGER
                )
            """)
        else:
            conn.execute("""
                CREATE TABLE execution_claims (
                    operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id),
                    claim_id TEXT NOT NULL UNIQUE,
                    request_digest TEXT NOT NULL,
                    claimed_at INTEGER NOT NULL,
                    lease_expires_at INTEGER NOT NULL,
                    CHECK(lease_expires_at > claimed_at)
                )
            """)
        module._validate_execution_claims_schema(conn)

with tempfile.TemporaryDirectory(prefix="claim-schema-validation-") as tmp:
    root = pathlib.Path(tmp)
    good = root / "good"
    bad = root / "bad"
    good.mkdir()
    bad.mkdir()

    test_schema(good, False)
    print("VALID_SCHEMA_ACCEPTED")

    try:
        test_schema(bad, True)
    except module.AuthorizationRegistrationError as exc:
        assert str(exc) == "execution_claim_schema_invalid"
        print("MALFORMED_SCHEMA_REJECTED")
    else:
        raise AssertionError("MALFORMED_SCHEMA_WAS_ACCEPTED")

print("ISOLATED_SCHEMA_TEST_PASS")
PY
