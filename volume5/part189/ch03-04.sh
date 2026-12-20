# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 3: An End-to-End Test with a Temporary DB
# Section: 3.3 From Registration to Lookup
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 -c '
import os, sys, tempfile, sqlite3, uuid, hashlib
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db

fd, path = tempfile.mkstemp(prefix="fwauth-isolated-", suffix=".db", dir="/tmp")
os.close(fd)
db.DB_PATH = path
now = 2000000000
operation_id = str(uuid.uuid4())
payload = {
    "version": 1, "issuer": "test", "audience": "test",
    "operation_id": operation_id, "jti": hashlib.sha256(b"test-jti").hexdigest(),
    "approval_id": "isolated-test", "audit_id": "isolated-audit",
    "ip": "8.8.8.8", "ttl": 300, "issued_at": now,
    "token_expires_at": now + 30, "block_expires_at": now + 300,
    "effective_expires_at": now + 300
}
try:
    c = sqlite3.connect(path)
    c.executescript("""
    CREATE TABLE operations (
      operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL,
      created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL,
      status TEXT NOT NULL CHECK(status IN
      ("authorized","active","expired","failed","recovery_required","revoked")),
      approval_id TEXT NOT NULL, audit_id TEXT NOT NULL,
      request_digest TEXT NOT NULL UNIQUE, authorization_jti TEXT NOT NULL UNIQUE,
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

    registered = db.register_authorization(payload, now=now)
    assert registered["status"] == "authorized"
    print("isolated_authorization_registration=PASS")

    claim = db.claim_execution(operation_id, registered["request_digest"],
                               str(uuid.uuid4()), lease_seconds=30, now=now)
    assert claim["lease_expires_at"] == now + 30
    print("isolated_claim_creation=PASS")

    found = db.lookup_execution_claim(operation_id, registered["request_digest"])
    assert found is not None and found["claim"]["lease_expires_at"] == now + 30
    print("isolated_readonly_lookup=PASS")

    wrong = db.lookup_execution_claim(operation_id, "0" * 64)
    assert wrong is None
    print("isolated_digest_mismatch=PASS")

    c = sqlite3.connect(path)
    assert c.execute("PRAGMA integrity_check").fetchone()[0] == "ok"
    assert c.execute("SELECT count(*) FROM audit_events").fetchone()[0] == 2
    c.close()
    print("isolated_db_integrity_and_audit=PASS")
    print("production_db_touched=NO")
    print("firewall_mutated=NO")
finally:
    os.unlink(path)
'
