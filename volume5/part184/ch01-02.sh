# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 184 — Chapter 1: The State DB
# Section: 1.2 Expiry
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c '
import sys, os, sqlite3, tempfile, uuid
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db

fd, path = tempfile.mkstemp(prefix="fa-expiry-test-", suffix=".sqlite")
os.close(fd)
old_path = db.DB_PATH
now = 2000000000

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
    ids = [str(uuid.uuid4()), str(uuid.uuid4()), str(uuid.uuid4())]
    for i, (op, expiry, status) in enumerate([
        (ids[0], now, "authorized"),
        (ids[1], now - 10, "authorized"),
        (ids[2], now - 10, "active")
    ]):
        con.execute(
            "INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
            (op, "8.8.8.8", now - 100, expiry, status,
             "approval-" + str(i), "audit-" + str(i),
             ("%064x" % (i + 1)), ("%064x" % (i + 11)))
        )
    con.commit()
    con.close()
    db.DB_PATH = path

    count = db.expire_authorized(now=now)
    print("expired_count=" + str(count) + ("=PASS" if count == 2 else "=FAIL"))

    con = sqlite3.connect(path)
    states = dict(con.execute(
        "SELECT operation_id,status FROM operations"
    ).fetchall())
    events = con.execute(
        "SELECT operation_id,event_type,event_at,actor FROM audit_events ORDER BY operation_id"
    ).fetchall()
    print("expired_records=" + str(sum(states[x] == "expired" for x in ids[:2])))
    print("active_preserved=" + ("PASS" if states[ids[2]] == "active" else "FAIL"))
    print("audit_event_count=" + str(len(events)) + ("=PASS" if len(events) == 2 else "=FAIL"))
    print("audit_event_types=" + str(all(e[1] == "authorization_expired" for e in events)))
    print("audit_actor=" + str(all(e[3] == "firewall-authorization-lifecycle" for e in events)))
    con.close()

    retry = db.expire_authorized(now=now)
    con = sqlite3.connect(path)
    total_events = con.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]
    con.close()
    print("repeat_expiration_count=" + str(retry) + ("=PASS" if retry == 0 else "=FAIL"))
    print("no_duplicate_audit=" + ("PASS" if total_events == 2 else "FAIL"))
finally:
    db.DB_PATH = old_path
    try:
        os.unlink(path)
    except FileNotFoundError:
        pass
'
