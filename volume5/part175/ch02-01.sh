# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 2: The Expiry Function
# Section: 2.1 Adding It to the Recording Module
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
from pathlib import Path
import shutil
p=Path("/usr/local/libexec/firewall_authorization_db.py")
t=Path("/root/firewall-authorization-tests/test_lifecycle.py")
pb=Path(str(p)+".pre-lifecycle-expiry")
tb=Path(str(t)+".pre-production-module-tests")
if pb.exists() or tb.exists() or "def expire_authorized(" in p.read_text():
    raise SystemExit("ABORT: backup or implementation already exists")
shutil.copy2(p,pb)
shutil.copy2(t,tb)
p.write_text(p.read_text()+"""
def expire_authorized(now=None):
    current = int(time.time()) if now is None else now
    if type(current) is not int:
        raise AuthorizationRegistrationError("invalid_expiration_time")
    connection = sqlite3.connect(DB_PATH, timeout=5, isolation_level=None)
    try:
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys=ON")
        connection.execute("PRAGMA busy_timeout=5000")
        connection.execute("BEGIN IMMEDIATE")
        rows = connection.execute(
            "SELECT operation_id, expires_at FROM operations WHERE status=? AND expires_at<=? ORDER BY operation_id",
            ("authorized", current)
        ).fetchall()
        expired = 0
        for row in rows:
            cur = connection.execute(
                "UPDATE operations SET status=? WHERE operation_id=? AND status=? AND expires_at<=?",
                ("expired", row["operation_id"], "authorized", current)
            )
            if cur.rowcount != 1:
                continue
            details = json.dumps(
                {"operation_id": row["operation_id"], "expires_at": row["expires_at"]},
                sort_keys=True, separators=(",", ":"), ensure_ascii=True
            )
            connection.execute(
                "INSERT INTO audit_events (operation_id,event_type,event_at,actor,details_json) VALUES (?,?,?,?,?)",
                (row["operation_id"], "authorization_expired", current,
                 "firewall-authorization-lifecycle", details)
            )
            expired += 1
        connection.execute("COMMIT")
        return expired
    except Exception:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise
    finally:
        connection.close()
""")
t.write_text("""import sqlite3, sys, tempfile, unittest
from pathlib import Path
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as lifecycle

class LifecycleTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.db=str(Path(self.tmp.name)/"test.db")
        self.old=lifecycle.DB_PATH
        lifecycle.DB_PATH=self.db
        c=sqlite3.connect(self.db)
        c.executescript("CREATE TABLE operations(operation_id TEXT PRIMARY KEY,ip TEXT NOT NULL,created_at INTEGER NOT NULL,expires_at INTEGER NOT NULL,status TEXT NOT NULL CHECK(status IN (\\\"authorized\\\",\\\"active\\\",\\\"expired\\\",\\\"failed\\\",\\\"recovery_required\\\",\\\"revoked\\\")),approval_id TEXT NOT NULL,audit_id TEXT NOT NULL,request_digest TEXT NOT NULL UNIQUE,authorization_jti TEXT NOT NULL UNIQUE,CHECK(expires_at>created_at)); CREATE TABLE audit_events(event_id INTEGER PRIMARY KEY AUTOINCREMENT,operation_id TEXT NOT NULL REFERENCES operations(operation_id),event_type TEXT NOT NULL,event_at INTEGER NOT NULL,actor TEXT NOT NULL,details_json TEXT NOT NULL CHECK(json_valid(details_json))); INSERT INTO operations VALUES (\\\"old\\\",\\\"203.0.113.10\\\",1,99,\\\"authorized\\\",\\\"a\\\",\\\"b\\\",\\\"d1\\\",\\\"j1\\\"),(\\\"future\\\",\\\"203.0.113.11\\\",1,101,\\\"authorized\\\",\\\"a\\\",\\\"b\\\",\\\"d2\\\",\\\"j2\\\"),(\\\"active\\\",\\\"203.0.113.12\\\",1,99,\\\"active\\\",\\\"a\\\",\\\"b\\\",\\\"d3\\\",\\\"j3\\\");")
        c.close()
    def tearDown(self):
        lifecycle.DB_PATH=self.old
        self.tmp.cleanup()
    def test_expiry_and_audit(self):
        self.assertEqual(lifecycle.expire_authorized(100),1)
        c=sqlite3.connect(self.db)
        self.assertEqual(c.execute("SELECT status FROM operations WHERE operation_id=\\\"old\\\"").fetchone()[0],"expired")
        self.assertEqual(c.execute("SELECT event_type FROM audit_events").fetchone()[0],"authorization_expired")
        c.close()
    def test_future_and_active_unchanged(self):
        lifecycle.expire_authorized(100)
        c=sqlite3.connect(self.db)
        self.assertEqual(c.execute("SELECT status FROM operations WHERE operation_id=\\\"future\\\"").fetchone()[0],"authorized")
        self.assertEqual(c.execute("SELECT status FROM operations WHERE operation_id=\\\"active\\\"").fetchone()[0],"active")
        c.close()
    def test_idempotent(self):
        self.assertEqual(lifecycle.expire_authorized(100),1)
        self.assertEqual(lifecycle.expire_authorized(100),0)
    def test_audit_failure_rolls_back(self):
        c=sqlite3.connect(self.db)
        c.execute("CREATE TRIGGER reject_audit BEFORE INSERT ON audit_events BEGIN SELECT RAISE(ABORT, \\\"fail\\\"); END")
        c.close()
        with self.assertRaises(sqlite3.IntegrityError):
            lifecycle.expire_authorized(100)
        c=sqlite3.connect(self.db)
        self.assertEqual(c.execute("SELECT status FROM operations WHERE operation_id=\\\"old\\\"").fetchone()[0],"authorized")
        self.assertEqual(c.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0],0)
        c.close()
    def test_invalid_time(self):
        with self.assertRaises(lifecycle.AuthorizationRegistrationError):
            lifecycle.expire_authorized(True)

if __name__ == "__main__":
    unittest.main(verbosity=2)
""")
print("BACKUPS:",pb,tb)
print("UPDATED:",p,t)
'
