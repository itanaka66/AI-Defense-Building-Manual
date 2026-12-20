# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 187 — Chapter 1: Writing the Tests First
# Run on: LXC401
# Script 2 of chapter 1 in this part

cat > /root/firewall-authorization-tests/test_execution_lifecycle.py <<'PY'
import sqlite3
import sys
import tempfile
import unittest
import uuid
from pathlib import Path

sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as lifecycle


class ExecutionLifecycleTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.db = str(Path(self.tmp.name) / "test.db")
        self.old_db = lifecycle.DB_PATH
        lifecycle.DB_PATH = self.db
        self.operation_id = str(uuid.uuid4())
        self.claim_id = str(uuid.uuid4())
        self.digest = "a" * 64
        c = sqlite3.connect(self.db)
        c.execute("PRAGMA foreign_keys=ON")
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
CREATE TABLE execution_claims (
 operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id),
 claim_id TEXT NOT NULL UNIQUE,
 request_digest TEXT NOT NULL,
 claimed_at INTEGER NOT NULL,
 lease_expires_at INTEGER NOT NULL,
 CHECK(lease_expires_at > claimed_at)
);
""")
        c.execute(
            """INSERT INTO operations VALUES
            (?, ?, 100, 200, 'authorized', ?, ?, ?, ?)""",
            (self.operation_id, "203.0.113.10", "approval-1", "audit-1",
             self.digest, "b" * 64)
        )
        c.commit()
        c.close()

    def tearDown(self):
        lifecycle.DB_PATH = self.old_db
        self.tmp.cleanup()

    def claim_row(self):
        c = sqlite3.connect(self.db)
        try:
            return c.execute(
                "SELECT claim_id, request_digest, claimed_at, lease_expires_at "
                "FROM execution_claims WHERE operation_id=?",
                (self.operation_id,)
            ).fetchone()
        finally:
            c.close()

    def status(self):
        c = sqlite3.connect(self.db)
        try:
            return c.execute(
                "SELECT status FROM operations WHERE operation_id=?",
                (self.operation_id,)
            ).fetchone()[0]
        finally:
            c.close()

    def test_claim_creates_exclusive_lease_without_changing_operation(self):
        result = lifecycle.claim_execution(
            self.operation_id, self.digest, self.claim_id,
            lease_seconds=30, now=150
        )
        self.assertEqual(result["claim_id"], self.claim_id)
        self.assertEqual(result["lease_expires_at"], 180)
        self.assertEqual(self.status(), "authorized")
        self.assertEqual(self.claim_row(),
                         (self.claim_id, self.digest, 150, 180))

    def test_duplicate_claim_is_rejected_even_after_lease_expiry(self):
        lifecycle.claim_execution(
            self.operation_id, self.digest, self.claim_id,
            lease_seconds=30, now=150
        )
        with self.assertRaises(lifecycle.AuthorizationRegistrationError):
            lifecycle.claim_execution(
                self.operation_id, self.digest, str(uuid.uuid4()),
                lease_seconds=30, now=181
            )
        self.assertEqual(self.status(), "authorized")

    def test_claim_rejects_expired_authorization(self):
        with self.assertRaises(lifecycle.AuthorizationRegistrationError):
            lifecycle.claim_execution(
                self.operation_id, self.digest, self.claim_id,
                lease_seconds=30, now=200
            )
        self.assertIsNone(self.claim_row())

    def test_claim_rejects_digest_mismatch(self):
        with self.assertRaises(lifecycle.AuthorizationRegistrationError):
            lifecycle.claim_execution(
                self.operation_id, "c" * 64, self.claim_id,
                lease_seconds=30, now=150
            )
        self.assertIsNone(self.claim_row())

    def test_active_transition_requires_verified_claim(self):
        with self.assertRaises(lifecycle.AuthorizationRegistrationError):
            lifecycle.mark_active(
                self.operation_id, self.digest, self.claim_id,
                verification_ref=None, now=151
            )
        self.assertEqual(self.status(), "authorized")

    def test_audit_failure_rolls_back_claim(self):
        c = sqlite3.connect(self.db)
        c.execute("""
CREATE TRIGGER reject_audit BEFORE INSERT ON audit_events
BEGIN SELECT RAISE(ABORT, "injected audit failure"); END
""")
        c.commit()
        c.close()
        with self.assertRaises(Exception):
            lifecycle.claim_execution(
                self.operation_id, self.digest, self.claim_id,
                lease_seconds=30, now=150
            )
        self.assertIsNone(self.claim_row())
        self.assertEqual(self.status(), "authorized")


if __name__ == "__main__":
    unittest.main(verbosity=2)
PY
chmod 600 /root/firewall-authorization-tests/test_execution_lifecycle.py
