# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 3: Applying It to the Production File
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 - <<'PY'
import importlib.util
import pathlib
import sqlite3
import sys
import tempfile

sys.path.insert(0, "/usr/local/libexec")
path = pathlib.Path("/usr/local/libexec/firewall_authorization_db.py")
spec = importlib.util.spec_from_file_location("firewall_authorization_db_final_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

def check(root, malformed):
    with sqlite3.connect(pathlib.Path(root) / "test.db") as conn:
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

with tempfile.TemporaryDirectory(prefix="claim-final-") as tmp:
    root = pathlib.Path(tmp)
    good = root / "good"
    bad = root / "bad"
    good.mkdir()
    bad.mkdir()

    check(good, False)
    print("PRODUCTION_SOURCE_VALID_SCHEMA_PASS")

    try:
        check(bad, True)
    except module.AuthorizationRegistrationError as exc:
        assert str(exc) == "execution_claim_schema_invalid"
        print("PRODUCTION_SOURCE_MALFORMED_SCHEMA_REJECT_PASS")
    else:
        raise AssertionError("MALFORMED_SCHEMA_ACCEPTED")

print("FINAL_ISOLATED_REGRESSION_PASS")
PY
