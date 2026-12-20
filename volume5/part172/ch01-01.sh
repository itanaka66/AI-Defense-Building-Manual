# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 1: Registration on LXC401
# Section: 1.1 Idempotency and Rejecting Conflicts
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import sys
import tempfile
import sqlite3
import uuid
import time
from pathlib import Path

sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db

with tempfile.TemporaryDirectory(prefix="fw-auth-test-") as tmp:
    db.DB_PATH = str(Path(tmp) / "test.db")

    c = sqlite3.connect(db.DB_PATH)
    c.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY,
        ip TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(status IN
          ("authorized","active","expired","failed","recovery_required","revoked")),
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
    CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL);
    """)
    c.commit()
    c.close()

    now = int(time.time())
    payload = {
        "version": 1,
        "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": str(uuid.uuid4()),
        "jti": uuid.uuid4().hex,
        "approval_id": "test-approval-001",
        "audit_id": "test-audit-001",
        "ip": "8.8.8.8",
        "ttl": 300,
        "issued_at": now,
        "token_expires_at": now + 60,
        "block_expires_at": now + 300,
        "effective_expires_at": now + 300,
    }

    def attempt(label, item):
        try:
            result = db.register_authorization(item, now=now)
            print(label, "SUCCESS", result["status"])
        except db.AuthorizationRegistrationError as exc:
            print(label, "REJECTED", str(exc))

    attempt("FIRST_REGISTER", payload)
    attempt("IDEMPOTENT_RETRY", payload)

    conflict = dict(payload)
    conflict["ip"] = "1.1.1.1"
    attempt("SAME_OPERATION_DIFFERENT_PAYLOAD", conflict)

    replay = dict(payload)
    replay["operation_id"] = str(uuid.uuid4())
    attempt("SAME_JTI_DIFFERENT_OPERATION", replay)

    c = sqlite3.connect(db.DB_PATH)
    print("FINAL_COUNTS",
          "operations=", c.execute("SELECT count(*) FROM operations").fetchone()[0],
          "audit_events=", c.execute("SELECT count(*) FROM audit_events").fetchone()[0])
    c.close()
'
