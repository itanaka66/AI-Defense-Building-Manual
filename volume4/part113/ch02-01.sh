# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 113 — Chapter 2: Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create unit tests for the shadow dry-run service
# Changes: shadow only (new test file created)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > tests/test_dry_run_service.py <<'PY'
import sqlite3
import unittest
from uuid import uuid4

from app.services.execution_gateway import (
    EXECUTION_SCHEMA,
    ExecutionIntegrityError,
    ProposalNotApprovedError,
    initialize_execution_schema,
)
from app.services.dry_run_service import simulate_approved_proposal


class TestDryRunService(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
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
                target_id TEXT NOT NULL
            );
        """)
        initialize_execution_schema(self.conn)
        self.proposal_id = str(uuid4())

    def tearDown(self):
        self.conn.close()

    def add_proposal(self, status="approved", decision="approved"):
        self.conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval
            ) VALUES (?, ?, 'temporary_block_ip', '8.8.8.8', 300, 1)
            """,
            (self.proposal_id, status),
        )
        self.conn.execute(
            """
            INSERT INTO action_approvals (
                approval_id, proposal_id, decision
            ) VALUES (?, ?, ?)
            """,
            (str(uuid4()), self.proposal_id, decision),
        )
        self.conn.commit()

    def test_approved_proposal_returns_simulation_only(self):
        self.add_proposal()

        result = simulate_approved_proposal(self.conn, self.proposal_id)

        self.assertEqual(result["outcome"], "simulated")
        self.assertIs(result["simulated"], True)
        self.assertIs(result["external_action_performed"], False)
        self.assertIs(result["approval_checked"], True)
        self.assertIs(result["persistent_state_changed"], False)
        self.assertNotIn("succeeded", result)

    def test_unapproved_proposal_is_rejected(self):
        self.add_proposal(status="pending")

        with self.assertRaises(ProposalNotApprovedError):
            simulate_approved_proposal(self.conn, self.proposal_id)

    def test_pending_approval_is_rejected(self):
        self.add_proposal(decision="pending")

        with self.assertRaises(ProposalNotApprovedError):
            simulate_approved_proposal(self.conn, self.proposal_id)

    def test_missing_proposal_is_rejected(self):
        with self.assertRaises(ProposalNotApprovedError):
            simulate_approved_proposal(self.conn, self.proposal_id)

    def test_dry_run_does_not_write_execution_or_audit_records(self):
        self.add_proposal()

        before_execution = self.conn.execute(
            "SELECT COUNT(*) FROM execution_records"
        ).fetchone()[0]
        before_audit = self.conn.execute(
            "SELECT COUNT(*) FROM audit_logs"
        ).fetchone()[0]

        simulate_approved_proposal(self.conn, self.proposal_id)

        after_execution = self.conn.execute(
            "SELECT COUNT(*) FROM execution_records"
        ).fetchone()[0]
        after_audit = self.conn.execute(
            "SELECT COUNT(*) FROM audit_logs"
        ).fetchone()[0]

        self.assertEqual(after_execution, before_execution)
        self.assertEqual(after_audit, before_audit)


if __name__ == "__main__":
    unittest.main()
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_dry_run_service.py
