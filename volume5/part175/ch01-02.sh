# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 1: Writing the Lifecycle Tests First
# Section: 1.2 Writing the Tests
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c 'from pathlib import Path; p=Path("/root/firewall-authorization-tests/test_lifecycle.py"); s="""import sqlite3
import tempfile
import unittest
from pathlib import Path

class LifecycleTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.conn = sqlite3.connect(str(Path(self.tmp.name) / "test.db"))
        self.conn.execute("PRAGMA foreign_keys=ON")
        self.conn.execute("CREATE TABLE operations (operation_id TEXT PRIMARY KEY, status TEXT NOT NULL CHECK(status IN (\"authorized\",\"active\",\"expired\",\"failed\",\"recovery_required\",\"revoked\")), expires_at INTEGER NOT NULL)")
        self.conn.execute("CREATE TABLE audit_events (event_id INTEGER PRIMARY KEY AUTOINCREMENT, operation_id TEXT NOT NULL REFERENCES operations(operation_id), event_type TEXT NOT NULL, event_at INTEGER NOT NULL, actor TEXT NOT NULL, details_json TEXT NOT NULL)")
        self.conn.executemany("INSERT INTO operations VALUES(?,?,?)", [("old","authorized",99),("valid","authorized",101),("active","active",99)])
        self.conn.commit()

    def tearDown(self):
        self.conn.close()
        self.tmp.cleanup()

    def expire(self, now, fail_audit=False):
        rows = self.conn.execute("SELECT operation_id FROM operations WHERE status=? AND expires_at<=?", ("authorized",now)).fetchall()
        count = 0
        for (op,) in rows:
            self.conn.execute("SAVEPOINT one_expiry")
            try:
                cur = self.conn.execute("UPDATE operations SET status=? WHERE operation_id=? AND status=? AND expires_at<=?", ("expired",op,"authorized",now))
                if cur.rowcount == 1:
                    if fail_audit:
                        raise RuntimeError("injected audit failure")
                    self.conn.execute("INSERT INTO audit_events(operation_id,event_type,event_at,actor,details_json) VALUES(?,?,?,?,?)", (op,"authorization_expired",now,"firewall-authorization-lifecycle","{}"))
                    count += 1
                self.conn.execute("RELEASE one_expiry")
            except Exception:
                self.conn.execute("ROLLBACK TO one_expiry")
                self.conn.execute("RELEASE one_expiry")
                raise
        self.conn.commit()
        return count

    def test_expired_authorized(self):
        self.assertEqual(self.expire(100),1)
        self.assertEqual(self.conn.execute("SELECT status FROM operations WHERE operation_id=\"old\"").fetchone()[0],"expired")
        self.assertEqual(self.conn.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0],1)

    def test_unexpired_unchanged(self):
        self.expire(100)
        self.assertEqual(self.conn.execute("SELECT status FROM operations WHERE operation_id=\"valid\"").fetchone()[0],"authorized")

    def test_active_unchanged(self):
        self.expire(100)
        self.assertEqual(self.conn.execute("SELECT status FROM operations WHERE operation_id=\"active\"").fetchone()[0],"active")

    def test_audit_failure_rolls_back(self):
        with self.assertRaises(RuntimeError):
            self.expire(100,True)
        self.assertEqual(self.conn.execute("SELECT status FROM operations WHERE operation_id=\"old\"").fetchone()[0],"authorized")
        self.assertEqual(self.conn.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0],0)

    def test_repeated_run_no_duplicate_audit(self):
        self.assertEqual(self.expire(100),1)
        self.assertEqual(self.expire(100),0)
        self.assertEqual(self.conn.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0],1)

if __name__ == "__main__":
    unittest.main(verbosity=2)
"""; p.write_text(s); p.chmod(0o600); print("CREATED",p,"bytes",p.stat().st_size,"mode",oct(p.stat().st_mode & 0o777))'
