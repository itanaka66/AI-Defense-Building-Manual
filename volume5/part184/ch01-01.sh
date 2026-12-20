# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 184 — Chapter 1: The State DB
# Section: 1.1 Registration
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import sys, os, sqlite3, tempfile, uuid
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db

fd, path = tempfile.mkstemp(prefix="fa-db-test-", suffix=".sqlite")
os.close(fd)
old_path = db.DB_PATH
now = 2000000000

def payload(op=None, jti=None, approval="approval-1"):
    return {
        "version": 1, "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": op or str(uuid.uuid4()),
        "jti": jti or ("a" * 64),
        "approval_id": approval, "audit_id": "audit-1",
        "ip": "8.8.8.8", "ttl": 900, "issued_at": now,
        "token_expires_at": now + 30, "block_expires_at": now + 900,
        "effective_expires_at": now + 900
    }

def check(label, fn, expected=None):
    try:
        result = fn()
        outcome = "OK" if expected is None else "UNEXPECTED_ACCEPT"
        print(label + "=" + outcome + ":" + str(result))
    except Exception as e:
        name = str(e)
        print(label + "=REJECT:" + name)

try:
    con = sqlite3.connect(path)
    con.executescript("""
    PRAGMA foreign_keys=ON;
    CREATE TABLE operations (
      operation_id TEXT PRIMARY KEY,
      ip TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      expires_at INTEGER NOT NULL CHECK(expires_at > created_at),
      status TEXT NOT NULL CHECK(status IN
        ("authorized","active","expired","failed","recovery_required","revoked")),
      approval_id TEXT NOT NULL,
      audit_id TEXT NOT NULL,
      request_digest TEXT NOT NULL UNIQUE,
      authorization_jti TEXT NOT NULL UNIQUE
    );
    CREATE TABLE audit_events (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      operation_id TEXT NOT NULL REFERENCES operations(operation_id),
      event_type TEXT NOT NULL,
      event_at INTEGER NOT NULL,
      actor TEXT NOT NULL,
      details_json TEXT NOT NULL CHECK(json_valid(details_json))
    );
    """)
    con.close()
    db.DB_PATH = path

    p1 = payload()
    r1 = db.register_authorization(p1, now=now)
    print("initial_registration=ACCEPT:" + r1["status"])

    r2 = db.register_authorization(p1, now=now)
    print("idempotent_retry=ACCEPT:" + r2["status"])

    changed = dict(p1)
    changed["approval_id"] = "different-approval"
    check("operation_id_conflict", lambda: db.register_authorization(changed, now=now))

    replay = payload(jti=p1["jti"])
    check("jti_reuse", lambda: db.register_authorization(replay, now=now))

    found = db.lookup_authorization(p1["operation_id"], r1["request_digest"])
    print("lookup_match=" + ("ACCEPT" if found is not None else "FAIL"))
    print("lookup_digest_mismatch=" + ("PASS" if db.lookup_authorization(p1["operation_id"], "0" * 64) is None else "FAIL"))

    p2 = payload(jti="b" * 64)
    con = sqlite3.connect(path)
    con.execute("""
      CREATE TRIGGER reject_audit BEFORE INSERT ON audit_events
      BEGIN SELECT RAISE(ABORT, "forced_audit_failure"); END;
    """)
    con.commit()
    con.close()
    check("audit_failure_rollback", lambda: db.register_authorization(p2, now=now))
    con = sqlite3.connect(path)
    count = con.execute("SELECT COUNT(*) FROM operations WHERE operation_id=?", (p2["operation_id"],)).fetchone()[0]
    print("rollback_operation_count=" + str(count) + ("=PASS" if count == 0 else "=FAIL"))
    con.close()
finally:
    db.DB_PATH = old_path
    try:
        os.unlink(path)
    except FileNotFoundError:
        pass
'
