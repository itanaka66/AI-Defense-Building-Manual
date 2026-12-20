# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 207 — Chapter 2: Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_execution_claim_gate.py <<'PY'
import sqlite3
import tempfile
import time
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from app.services import analysis_history
from app.services import firewall_authorization_outbox as auth_outbox
from app.services import firewall_claim_outbox as claim_outbox
from app.services.execution_gateway import (
    ExecutionIntegrityError,
    claim_execution_from_database,
    initialize_execution_schema,
    start_execution_from_database,
)


class TestFirewallExecutionClaimGate(unittest.TestCase):
    def setUp(self):
        self.tempdir = tempfile.TemporaryDirectory()
        self.db_path = Path(self.tempdir.name) / "gate.db"
        self.proposal_id = str(uuid4())
        self.digest = "a" * 64
        self.claim_id = str(uuid4())

        conn = sqlite3.connect(self.db_path)
        conn.execute("PRAGMA foreign_keys = ON")
        conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
            );
            CREATE TABLE action_approvals (
                proposal_id TEXT PRIMARY KEY,
                decision TEXT NOT NULL
            );
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT,
                actor_principal_id TEXT
            );
        """)
        initialize_execution_schema(conn)
        conn.execute(
            "INSERT INTO action_proposals VALUES (?, 'approved', "
            "'temporary_block_ip', '8.8.8.8', 300, 1)",
            (self.proposal_id,),
        )
        conn.execute(
            "INSERT INTO action_approvals VALUES (?, 'approved')",
            (self.proposal_id,),
        )
        conn.commit()
        conn.close()

        with patch.object(analysis_history, "DB_PATH", self.db_path):
            claimed = claim_execution_from_database(
                self.proposal_id, "claim-gate-test"
            )
        self.execution_id = claimed["execution_id"]

        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute("BEGIN")
        auth_outbox.initialize_schema(conn)
        claim_outbox.initialize_schema(conn)
        now_text = str(time.time())
        conn.execute(
            """
            INSERT INTO firewall_authorization_outbox (
                operation_id, execution_id, jti, token, request_digest,
                status, created_at, registered_at
            ) VALUES (?, ?, ?, ?, ?, 'registered', ?, ?)
            """,
            (
                self.execution_id, self.execution_id, "b" * 64,
                "test-token", self.digest, now_text, now_text,
            ),
        )
        claim_outbox.enqueue_claim(
            conn,
            operation_id=self.execution_id,
            request_digest=self.digest,
            claim_id=self.claim_id,
            created_at=now_text,
        )
        conn.execute(
            "UPDATE firewall_claim_outbox SET status = 'unknown' "
            "WHERE operation_id = ?",
            (self.execution_id,),
        )
        conn.commit()
        conn.close()

    def tearDown(self):
        self.tempdir.cleanup()

    def _mark_valid_claim(self):
        now = int(time.time())
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        conn.execute("BEGIN")
        result = claim_outbox.mark_claimed(
            conn,
            operation_id=self.execution_id,
            request_digest=self.digest,
            claim_id=self.claim_id,
            claimed_at=now - 1,
            lease_expires_at=now + 29,
            response_json="{}",
            now=now,
        )
        self.assertTrue(result)
        conn.commit()
        conn.close()

    def _start(self):
        with patch.object(analysis_history, "DB_PATH", self.db_path):
            return start_execution_from_database(
                self.execution_id, "claim-gate-test"
            )

    def _assert_still_claimed(self):
        conn = sqlite3.connect(self.db_path)
        try:
            status = conn.execute(
                "SELECT status FROM execution_records WHERE execution_id = ?",
                (self.execution_id,),
            ).fetchone()[0]
            self.assertEqual(status, "claimed")
        finally:
            conn.close()

    def test_missing_claim_is_rejected(self):
        conn = sqlite3.connect(self.db_path)
        conn.execute(
            "DELETE FROM firewall_claim_outbox WHERE operation_id = ?",
            (self.execution_id,),
        )
        conn.commit()
        conn.close()
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_unknown_claim_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_digest_mismatch_is_rejected(self):
        self._mark_valid_claim()
        conn = sqlite3.connect(self.db_path)
        conn.execute(
            "UPDATE firewall_claim_outbox SET request_digest = ? "
            "WHERE operation_id = ?",
            ("c" * 64, self.execution_id),
        )
        conn.commit()
        conn.close()
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_expired_claim_is_rejected(self):
        self._mark_valid_claim()
        conn = sqlite3.connect(self.db_path)
        now = int(time.time())
        conn.execute(
            "UPDATE firewall_claim_outbox SET claimed_at = ?, "
            "lease_expires_at = ? WHERE operation_id = ?",
            (now - 31, now - 1, self.execution_id),
        )
        conn.commit()
        conn.close()
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_valid_claim_starts_execution(self):
        self._mark_valid_claim()
        result = self._start()
        self.assertEqual(result["status"], "executing")


if __name__ == "__main__":
    unittest.main()
PY
