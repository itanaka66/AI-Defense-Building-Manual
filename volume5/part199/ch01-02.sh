# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 1: Testing the Current DB Functions
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 - <<'PY'
import importlib.util
import pathlib
import sqlite3
import sys
import tempfile
import uuid
import unittest

sys.path.insert(0, "/usr/local/libexec")
spec = importlib.util.spec_from_file_location(
    "firewall_authorization_db_test",
    "/usr/local/libexec/firewall_authorization_db.py"
)
DB = importlib.util.module_from_spec(spec)
spec.loader.exec_module(DB)

class ClaimIsolationTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="claim-isolated-")
        DB.DB_PATH = str(pathlib.Path(self.tmp.name) / "test.db")
        self.operation_id = str(uuid.uuid4())
        self.claim_id = str(uuid.uuid4())
        self.digest = "a" * 64
        self.now = 1000
        with sqlite3.connect(DB.DB_PATH) as conn:
            conn.executescript("""
                CREATE TABLE operations (
                    operation_id TEXT PRIMARY KEY,
                    ip TEXT NOT NULL,
                    created_at INTEGER NOT NULL,
                    expires_at INTEGER NOT NULL,
                    status TEXT NOT NULL,
                    approval_id TEXT NOT NULL,
                    audit_id TEXT NOT NULL,
                    request_digest TEXT NOT NULL,
                    authorization_jti TEXT NOT NULL
                );
                CREATE TABLE audit_events (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    operation_id TEXT NOT NULL,
                    event_type TEXT NOT NULL,
                    event_at INTEGER NOT NULL,
                    actor TEXT NOT NULL,
                    details_json TEXT NOT NULL
                );
            """)
            conn.execute(
                "INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
                (self.operation_id, "203.0.113.10", 900, 2000,
                 "authorized", "approval", "audit", self.digest, "jti")
            )

    def tearDown(self):
        self.tmp.cleanup()

    def test_initial_claim_and_idempotent_retry(self):
        first = DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now)
        second = DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now + 1)
        self.assertEqual(first, second)
        self.assertEqual(first["lease_expires_at"] - first["claimed_at"], 30)

    def test_different_claim_id_conflicts(self):
        DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now)
        with self.assertRaisesRegex(DB.AuthorizationRegistrationError, "execution_claim_conflict"):
            DB.claim_execution(self.operation_id, self.digest, str(uuid.uuid4()), now=self.now)

    def test_duplicate_claim_id_across_operations_rejected(self):
        DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now)
        other_id = str(uuid.uuid4())
        with sqlite3.connect(DB.DB_PATH) as conn:
            conn.execute(
                "INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
                (other_id, "203.0.113.11", 900, 2000,
                 "authorized", "approval2", "audit2", self.digest, "jti2")
            )
        with self.assertRaises(DB.AuthorizationRegistrationError):
            DB.claim_execution(other_id, self.digest, self.claim_id, now=self.now)

    def test_expired_claim_is_not_reusable(self):
        DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now)
        with self.assertRaisesRegex(DB.AuthorizationRegistrationError, "recovery_required"):
            DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now + 30)

    def test_lookup_is_read_only(self):
        DB.claim_execution(self.operation_id, self.digest, self.claim_id, now=self.now)
        before = pathlib.Path(DB.DB_PATH).read_bytes()
        result = DB.lookup_execution_claim(self.operation_id, self.digest)
        after = pathlib.Path(DB.DB_PATH).read_bytes()
        self.assertEqual(result["claim"]["claim_id"], self.claim_id)
        self.assertEqual(before, after)

    def test_lookup_rejects_missing_claim_schema(self):
        with sqlite3.connect(DB.DB_PATH) as conn:
            conn.execute("DROP TABLE IF EXISTS execution_claims")
        with self.assertRaisesRegex(DB.AuthorizationRegistrationError, "claim_schema_missing"):
            DB.lookup_execution_claim(self.operation_id, self.digest)

unittest.main(verbosity=2)
PY
