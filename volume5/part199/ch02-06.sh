# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 2: Building the Schema Check
# Section: 2.4 Testing the Candidate
# Run on: LXC401
# Script 6 of chapter 2 in this part

python3 - <<'PY'
import importlib.util
import pathlib
import sqlite3
import sys
import tempfile
import uuid

sys.path.insert(0, "/usr/local/libexec")
path = pathlib.Path("/tmp/firewall_authorization_db.schema-candidate.py")
spec = importlib.util.spec_from_file_location("claim_schema_candidate", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

def setup_db(db_path, malformed=False):
    module.DB_PATH = str(db_path)
    operation_id = str(uuid.uuid4())
    digest = "a" * 64
    with sqlite3.connect(db_path) as conn:
        conn.executescript("""
            CREATE TABLE operations (
                operation_id TEXT PRIMARY KEY,
                ip TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                expires_at INTEGER NOT NULL,
                status TEXT NOT NULL,
                approval_id TEXT NOT NULL,
                audit_id TEXT NOT NULL,
                request_digest TEXT NOT NULL,
                authorization_jti TEXT NOT NULL
            );
            CREATE TABLE audit_events (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                operation_id TEXT NOT NULL,
                event_type TEXT NOT NULL,
                event_at INTEGER NOT NULL,
                actor TEXT NOT NULL,
                details_json TEXT NOT NULL
            );
        """)
        if malformed:
            conn.execute("""
                CREATE TABLE execution_claims (
                    operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id),
                    claim_id TEXT NOT NULL,
                    request_digest TEXT NOT NULL,
                    claimed_at INTEGER NOT NULL,
                    lease_expires_at INTEGER NOT NULL,
                    CHECK(lease_expires_at > claimed_at)
                )
            """)
        conn.execute(
            "INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
            (operation_id, "203.0.113.10", 900, 2000,
             "authorized", "approval", "audit", digest, "jti")
        )
    return operation_id, digest

with tempfile.TemporaryDirectory(prefix="claim-execution-integration-") as tmp:
    root = pathlib.Path(tmp)

    good_id, good_digest = setup_db(root / "good.db")
    claim_id = str(uuid.uuid4())
    first = module.claim_execution(
        good_id, good_digest, claim_id, now=1000
    )
    second = module.claim_execution(
        good_id, good_digest, claim_id, now=1001
    )
    assert first == second
    print("VALID_CLAIM_AND_IDEMPOTENCY_PASS")

    bad_id, bad_digest = setup_db(root / "bad.db", malformed=True)
    bad_claim_id = str(uuid.uuid4())
    try:
        module.claim_execution(
            bad_id, bad_digest, bad_claim_id, now=1000
        )
    except module.AuthorizationRegistrationError as exc:
        assert str(exc) == "execution_claim_schema_invalid"
        print("MALFORMED_SCHEMA_REJECTED_BY_CLAIM_EXECUTION")
    else:
        raise AssertionError("MALFORMED_SCHEMA_WAS_ACCEPTED")

    with sqlite3.connect(root / "bad.db") as conn:
        claims = conn.execute(
            "SELECT COUNT(*) FROM execution_claims"
        ).fetchone()[0]
        audits = conn.execute(
            "SELECT COUNT(*) FROM audit_events"
        ).fetchone()[0]
    assert claims == 0
    assert audits == 0
    print("REJECTION_ROLLBACK_PASS")

print("CLAIM_EXECUTION_INTEGRATION_PASS")
PY
