# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 2: The Claiming Function
# Section: 2.3 Writing Tests
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > tests/test_execution_authorization_claim.py <<'PY'
import sqlite3
import unittest
from uuid import uuid4

from app.services.execution_gateway import (
    ExecutionIntegrityError,
    claim_execution_for_authorization,
    initialize_execution_schema,
)


class TestExecutionAuthorizationClaim(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
            );
            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                decision TEXT NOT NULL
            );
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                actor_principal_id TEXT
            );
        """)
        initialize_execution_schema(self.conn)
        self.proposal_id = str(uuid4())
        self.approval_id = str(uuid4())
        self.conn.execute(
            """
            INSERT INTO action_proposals
                (proposal_id, status, action_type, target_ip,
                 ttl_seconds, requires_human_approval)
            VALUES (?, 'approved', 'temporary_block_ip', '8.8.8.8', 300, 1)
            """,
            (self.proposal_id,),
        )
        self.conn.execute(
            """
            INSERT INTO action_approvals (approval_id, proposal_id, decision)
            VALUES (?, ?, 'approved')
            """,
            (self.approval_id, self.proposal_id),
        )
        self.conn.commit()

    def tearDown(self):
        self.conn.close()

    def claim(self):
        return claim_execution_for_authorization(
            self.conn,
            self.proposal_id,
            "test-executor",
            "principal-test",
        )

    def add_approval_audit(self):
        self.conn.execute(
            """
            INSERT INTO audit_logs
                (occurred_at, actor, action, target_type, target_id,
                 actor_principal_id)
            VALUES ('2026-12-12T00:00:00Z', 'tester',
                    'action_approved', 'action_proposal', ?, 'principal-test')
            """,
            (self.proposal_id,),
        )
        self.conn.commit()

    def execution_count(self):
        return self.conn.execute(
            "SELECT COUNT(*) FROM execution_records"
        ).fetchone()[0]

    def test_success_returns_approval_audit_and_proposal_metadata(self):
        self.add_approval_audit()
        result = self.claim()
        self.assertEqual(result["approval_id"], self.approval_id)
        self.assertEqual(result["audit_id"], "1")
        self.assertEqual(result["action_type"], "temporary_block_ip")
        self.assertEqual(result["target_ip"], "8.8.8.8")
        self.assertEqual(result["ttl_seconds"], 300)
        self.assertEqual(result["status"], "claimed")
        self.assertEqual(self.execution_count(), 1)

    def test_missing_approval_audit_rolls_back_claim(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()
        self.assertEqual(self.execution_count(), 0)

    def test_invalid_approval_uuid_rolls_back_claim(self):
        self.conn.execute(
            "UPDATE action_approvals SET approval_id = 'invalid' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        self.add_approval_audit()
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()
        self.assertEqual(self.execution_count(), 0)


if __name__ == "__main__":
    unittest.main()
PY
