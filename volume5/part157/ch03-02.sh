# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 157 — Chapter 3: Trying It with a Temporary DB
# Section: 3.2 Rolling Back When It Fails Midway
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 - <<'PY'
import os, sys, tempfile, sqlite3
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db
from firewall_authorization import FIELDS

with tempfile.TemporaryDirectory() as directory:
    db.DB_PATH = os.path.join(directory, "atomic-test.db")
    c = sqlite3.connect(db.DB_PATH)
    c.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL,
        created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(status IN (
            'authorized','active','expired','failed',
            'recovery_required','revoked')),
        approval_id TEXT NOT NULL, audit_id TEXT NOT NULL,
        request_digest TEXT NOT NULL UNIQUE,
        authorization_jti TEXT NOT NULL UNIQUE,
        CHECK(expires_at > created_at));
    CREATE TABLE audit_events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_id TEXT NOT NULL REFERENCES operations(operation_id),
        event_type TEXT NOT NULL, event_at INTEGER NOT NULL,
        actor TEXT NOT NULL,
        details_json TEXT NOT NULL CHECK(json_valid(details_json)));
    CREATE TRIGGER reject_audit BEFORE INSERT ON audit_events
    BEGIN SELECT RAISE(ABORT, 'injected_audit_failure'); END;
    """)
    c.close()

    payload = {
        "version": 1, "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": "6e3ba1c9-b3e9-46e3-80a3-d6849fea20cc",
        "jti": "b" * 64, "approval_id": "TEST-APPROVAL-ATOMIC",
        "audit_id": "TEST-AUDIT-ATOMIC", "ip": "8.8.8.8",
        "ttl": 300, "issued_at": 990, "token_expires_at": 1040,
        "block_expires_at": 1290, "effective_expires_at": 1290}
    assert set(payload) == FIELDS | {"effective_expires_at"}

    try:
        db.register_authorization(payload, now=1000)
        raise AssertionError("INJECTED_FAILURE_WAS_NOT_TRIGGERED")
    except db.AuthorizationRegistrationError as exc:
        print("EXPECTED_ERROR:", str(exc))

    c = sqlite3.connect(db.DB_PATH)
    print("OPERATIONS_AFTER_ROLLBACK:",
          c.execute("SELECT count(*) FROM operations").fetchone()[0])
    print("AUDIT_EVENTS_AFTER_ROLLBACK:",
          c.execute("SELECT count(*) FROM audit_events").fetchone()[0])
    c.close()

print("ATOMICITY_TEST_COMPLETED")
PY
