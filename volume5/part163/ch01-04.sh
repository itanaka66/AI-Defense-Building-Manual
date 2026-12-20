# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 1: Making Recording Idempotent
# Section: 1.3 Trying It with a Temporary DB
# Run on: LXC401
# Script 4 of chapter 1 in this part

python3 - <<'PY'
import sys, tempfile, sqlite3, uuid
from pathlib import Path

sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db

with tempfile.TemporaryDirectory(prefix="fwauth-idempotency-") as tmp:
    db.DB_PATH = str(Path(tmp) / "test.db")
    c = sqlite3.connect(db.DB_PATH)
    c.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL,
        created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(status IN
          ('authorized','active','expired','failed','recovery_required','revoked')),
        approval_id TEXT NOT NULL, audit_id TEXT NOT NULL,
        request_digest TEXT NOT NULL UNIQUE,
        authorization_jti TEXT NOT NULL UNIQUE,
        CHECK(expires_at > created_at)
    );
    CREATE TABLE audit_events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_id TEXT NOT NULL REFERENCES operations(operation_id),
        event_type TEXT NOT NULL, event_at INTEGER NOT NULL,
        actor TEXT NOT NULL, details_json TEXT NOT NULL CHECK(json_valid(details_json))
    );
    """)
    c.close()

    now = 1900000000
    payload = {
        "version": 1, "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": str(uuid.uuid4()), "jti": "a" * 64,
        "approval_id": str(uuid.uuid4()), "audit_id": "123",
        "ip": "8.8.8.8", "ttl": 300, "issued_at": now - 1,
        "token_expires_at": now + 50, "block_expires_at": now + 299,
        "effective_expires_at": now + 299,
    }

    first = db.register_authorization(payload, now=now)
    second = db.register_authorization(payload, now=now + 1)
    assert first["status"] == "authorized"
    assert second == first

    c = sqlite3.connect(db.DB_PATH)
    c.execute("UPDATE operations SET status='active' WHERE operation_id=?", (payload["operation_id"],))
    c.commit()
    c.close()

    third = db.register_authorization(payload, now=now + 2)
    assert third["status"] == "active"

    changed = dict(payload, ip="1.1.1.1")
    try:
        db.register_authorization(changed, now=now + 2)
        raise AssertionError("operation conflict was accepted")
    except db.AuthorizationRegistrationError as e:
        assert str(e) == "operation_id_conflict"

    replay = dict(payload, operation_id=str(uuid.uuid4()))
    try:
        db.register_authorization(replay, now=now + 2)
        raise AssertionError("JTI replay was accepted")
    except db.AuthorizationRegistrationError as e:
        assert str(e) == "authorization_replay_conflict"

    c = sqlite3.connect(db.DB_PATH)
    operations = c.execute("SELECT COUNT(*) FROM operations").fetchone()[0]
    audits = c.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]
    status = c.execute("SELECT status FROM operations").fetchone()[0]
    c.close()

    assert operations == 1
    assert audits == 1
    assert status == "active"
    print("PASS: initial registration")
    print("PASS: exact duplicate is idempotent")
    print("PASS: active status is preserved")
    print("PASS: operation conflict rejected")
    print("PASS: JTI replay rejected")
    print("PASS: operations=1, audit_events=1")
PY
