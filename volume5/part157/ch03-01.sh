# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 157 — Chapter 3: Trying It with a Temporary DB
# Section: 3.1 Rejecting a Second Registration
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import os
import sys
import tempfile
import sqlite3
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db
from firewall_authorization import FIELDS

with tempfile.TemporaryDirectory() as directory:
    db.DB_PATH = os.path.join(directory, "test.db")
    connection = sqlite3.connect(db.DB_PATH)
    connection.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY,
        ip TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(status IN (
            'authorized','active','expired','failed',
            'recovery_required','revoked'
        )),
        approval_id TEXT NOT NULL,
        audit_id TEXT NOT NULL,
        request_digest TEXT NOT NULL UNIQUE,
        authorization_jti TEXT NOT NULL UNIQUE,
        CHECK(expires_at > created_at)
    );
    CREATE TABLE audit_events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_id TEXT NOT NULL REFERENCES operations(operation_id),
        event_type TEXT NOT NULL,
        event_at INTEGER NOT NULL,
        actor TEXT NOT NULL,
        details_json TEXT NOT NULL CHECK(json_valid(details_json))
    );
    """)
    connection.close()

    payload = {
        "version": 1,
        "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": "6e3ba1c9-b3e9-46e3-80a3-d6849fea20cc",
        "jti": "a" * 64,
        "approval_id": "TEST-APPROVAL-REPLAY",
        "audit_id": "TEST-AUDIT-REPLAY",
        "ip": "8.8.8.8",
        "ttl": 300,
        "issued_at": 990,
        "token_expires_at": 1040,
        "block_expires_at": 1290,
        "effective_expires_at": 1290,
    }
    assert set(payload) == FIELDS | {"effective_expires_at"}

    first = db.register_authorization(payload, now=1000)
    print("FIRST_REGISTRATION:", first["status"])

    try:
        db.register_authorization(payload, now=1000)
        raise AssertionError("REPLAY_WAS_ACCEPTED")
    except db.AuthorizationRegistrationError as exc:
        print("SECOND_REGISTRATION_REJECTED:", str(exc))

    connection = sqlite3.connect(db.DB_PATH)
    print("OPERATIONS_COUNT:", connection.execute(
        "SELECT count(*) FROM operations"
    ).fetchone()[0])
    print("AUDIT_EVENTS_COUNT:", connection.execute(
        "SELECT count(*) FROM audit_events"
    ).fetchone()[0])
    print("STORED_STATUS:", connection.execute(
        "SELECT status FROM operations"
    ).fetchone()[0])
    connection.close()

print("TEMP_DB_REPLAY_TEST_COMPLETED")
PY
