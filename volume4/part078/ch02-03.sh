# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 2: Integration Tests for the Approval API
# Section: 2.2 Adding Integration Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. CREATE ISOLATED APPROVAL INTEGRATION TEST ====="
cat > tests/test_approval_integration.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens


class TestApprovalIntegration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="approval-integration-"
        )
        cls.db_path = Path(cls.temp_dir.name) / "isolated.db"

        cls.history_patch = patch.object(
            analysis_history, "DB_PATH", cls.db_path
        )
        cls.token_patch = patch.object(
            api_tokens, "DB_PATH", cls.db_path
        )
        cls.history_patch.start()
        cls.token_patch.start()

        conn = sqlite3.connect(cls.db_path)
        try:
            conn.executescript("""
                CREATE TABLE action_proposals (
                    proposal_id TEXT PRIMARY KEY,
                    status TEXT NOT NULL
                );

                CREATE TABLE action_approvals (
                    proposal_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL,
                    decided_by TEXT,
                    decided_at TEXT
                );

                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL,
                    reason TEXT
                );
            """)
            conn.commit()
        finally:
            conn.close()

        api_tokens.initialize_api_token_store()

        cls.approve_token_id, cls.approve_token = api_tokens.issue_token(
            "isolated-approval-test",
            {"approve"},
            1,
        )
        cls.read_token_id, cls.read_token = api_tokens.issue_token(
            "isolated-read-test",
            {"read"},
            1,
        )

        # Do not use a TestClient context manager: that would start lifespan.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()
        cls.token_patch.stop()
        cls.history_patch.stop()
        cls.temp_dir.cleanup()

    def setUp(self):
        self.proposal_id = str(uuid4())
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                "INSERT INTO action_proposals VALUES (?, 'pending')",
                (self.proposal_id,),
            )
            conn.execute(
                "INSERT INTO action_approvals "
                "(proposal_id, decision) VALUES (?, 'pending')",
                (self.proposal_id,),
            )
            conn.commit()
        finally:
            conn.close()

    def post(self, decision="approve", token=None, reason_marker=True,
             reason=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"

        kwargs = {"headers": headers}
        if reason_marker:
            kwargs["json"] = {"reason": reason} if reason is not None else {}

        return self.client.post(
            f"/api/v1/approvals/{self.proposal_id}/{decision}",
            **kwargs,
        )

    def test_real_token_approval_reason_audit_and_duplicate_conflict(self):
        reason = (
            "Reviewed; password=top-secret; "
            "contact user@example.com; IP 8.8.8.8"
        )
        response = self.post(
            token=self.approve_token,
            reason=reason,
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "approved")
        self.assertEqual(
            response.json()["decided_by"], self.approve_token_id
        )

        conn = sqlite3.connect(self.db_path)
        try:
            proposal = conn.execute(
                "SELECT status FROM action_proposals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()
            approval = conn.execute(
                "SELECT decision, decided_by, decided_at "
                "FROM action_approvals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()
            audit = conn.execute(
                "SELECT actor, action, target_type, target_id, reason "
                "FROM audit_logs WHERE target_id=?",
                (self.proposal_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(proposal, ("approved",))
        self.assertEqual(approval[0], "approved")
        self.assertEqual(approval[1], self.approve_token_id)
        self.assertTrue(approval[2])
        self.assertEqual(audit[0], self.approve_token_id)
        self.assertEqual(audit[1], "action_approved")
        self.assertEqual(audit[2], "action_proposal")
        self.assertEqual(audit[3], self.proposal_id)

        safe_reason = audit[4]
        self.assertNotIn("top-secret", safe_reason)
        self.assertNotIn("user@example.com", safe_reason)
        self.assertNotIn("8.8.8.8", safe_reason)
        self.assertIn("[REDACTED_SECRET]", safe_reason)
        self.assertIn("[REDACTED_EMAIL]", safe_reason)
        self.assertIn("[REDACTED_IP]", safe_reason)

        duplicate = self.post(token=self.approve_token)
        self.assertEqual(duplicate.status_code, 409)

    def test_rejection_without_reason_is_supported(self):
        response = self.post(
            decision="reject",
            token=self.approve_token,
            reason_marker=False,
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "rejected")

        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute(
                "SELECT p.status, a.decision, l.action, l.reason "
                "FROM action_proposals p "
                "JOIN action_approvals a USING(proposal_id) "
                "JOIN audit_logs l ON l.target_id=p.proposal_id "
                "WHERE p.proposal_id=?",
                (self.proposal_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(row, ("rejected", "rejected", "action_rejected", None))

    def test_read_only_token_cannot_approve(self):
        response = self.post(token=self.read_token)
        self.assertEqual(response.status_code, 403)

    def test_missing_token_is_rejected(self):
        response = self.post(token=None)
        self.assertEqual(response.status_code, 401)

    def test_blank_reason_is_rejected_without_database_change(self):
        response = self.post(
            token=self.approve_token,
            reason="   ",
        )
        self.assertEqual(response.status_code, 422)

        conn = sqlite3.connect(self.db_path)
        try:
            status = conn.execute(
                "SELECT status FROM action_proposals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()[0]
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE target_id=?",
                (self.proposal_id,),
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(status, "pending")
        self.assertEqual(audit_count, 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
PY

chmod 0644 tests/test_approval_integration.py

echo
echo "===== 2. RUN ISOLATED INTEGRATION TESTS ====="
PYTHONDONTWRITEBYTECODE=1 \
PYTHONPATH=/opt/ai-defense-manager \
./venv/bin/python -m unittest \
  tests.test_approval_integration -v

echo
echo "===== 3. TEST FILE METADATA ====="
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes' \
  tests/test_approval_integration.py

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
