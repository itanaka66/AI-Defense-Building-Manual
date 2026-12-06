sudo -i bash <<'ROOT'
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. APPLY APPROVE SCOPE ====="
python3 - <<'PY'
from pathlib import Path
p = Path("app/services/api_tokens.py")
s = p.read_text()
old = 'ALLOWED_SCOPES = frozenset({"read", "analyze"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve"})'
if old in s:
    s = s.replace(old, new, 1)
elif new not in s:
    raise SystemExit("Unexpected ALLOWED_SCOPES; refusing to modify")
p.write_text(s)
print("APPROVE_SCOPE_READY")
PY

echo
echo "===== 2. REGISTER APPROVAL ROUTER ====="
python3 - <<'PY'
from pathlib import Path
p = Path("app/main.py")
s = p.read_text()
imp = "from app.api.approvals import router as approvals_router"
anchor = "from app.api.wazuh import router as wazuh_router"

if imp not in s:
    if anchor not in s:
        raise SystemExit("Wazuh router import not found")
    s = s.replace(anchor, anchor + "\n" + imp, 1)

reg = "app.include_router(approvals_router)"
anchor_reg = "app.include_router(wazuh_router)"
if reg not in s:
    if anchor_reg not in s:
        raise SystemExit("Wazuh router registration not found")
    s = s.replace(anchor_reg, anchor_reg + "\n" + reg, 1)

p.write_text(s)
print("APPROVAL_ROUTER_READY")
PY

echo
echo "===== 3. CREATE APPROVAL TESTS ====="
cat > tests/test_action_approval.py <<'PY'
import sqlite3
import unittest
from contextlib import contextmanager
from unittest.mock import patch
from uuid import uuid4

from app.services.action_approval import (
    ApprovalIntegrityError,
    DecisionConflictError,
    ProposalNotFoundError,
    decide_action,
)
from app.services.api_tokens import ALLOWED_SCOPES


class TestActionApproval(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL
            );
            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT UNIQUE NOT NULL,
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
                target_id TEXT NOT NULL
            );
        """)
        self.proposal_id = str(uuid4())
        self.conn.execute(
            "INSERT INTO action_proposals VALUES (?, 'pending')",
            (self.proposal_id,),
        )
        self.conn.execute(
            """INSERT INTO action_approvals
               (approval_id, proposal_id, decision)
               VALUES (?, ?, 'pending')""",
            (str(uuid4()), self.proposal_id),
        )
        self.conn.commit()

        @contextmanager
        def fake_connection():
            yield self.conn

        self.fake_connection = fake_connection

    def tearDown(self):
        self.conn.close()

    def decide(self, decision, actor="a" * 32):
        with patch(
            "app.services.action_approval._connection",
            self.fake_connection,
        ):
            return decide_action(self.proposal_id, decision, actor)

    def test_approve_updates_records_and_audit(self):
        result = self.decide("approved")
        proposal = self.conn.execute(
            "SELECT status FROM action_proposals"
        ).fetchone()
        approval = self.conn.execute(
            "SELECT decision, decided_by, decided_at FROM action_approvals"
        ).fetchone()
        audit = self.conn.execute(
            "SELECT actor, action, target_id FROM audit_logs"
        ).fetchone()
        self.assertEqual(proposal["status"], "approved")
        self.assertEqual(approval["decision"], "approved")
        self.assertEqual(approval["decided_by"], "a" * 32)
        self.assertTrue(approval["decided_at"])
        self.assertEqual(audit["action"], "action_approved")
        self.assertEqual(audit["target_id"], self.proposal_id)
        self.assertEqual(result["decision"], "approved")

    def test_reject_records_rejection(self):
        result = self.decide("rejected")
        self.assertEqual(result["decision"], "rejected")
        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "rejected",
        )
        self.assertEqual(
            self.conn.execute("SELECT decision FROM action_approvals").fetchone()[0],
            "rejected",
        )
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_second_decision_conflicts(self):
        self.decide("approved")
        with self.assertRaises(DecisionConflictError):
            self.decide("rejected", "b" * 32)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_unknown_proposal(self):
        with patch(
            "app.services.action_approval._connection",
            self.fake_connection,
        ):
            with self.assertRaises(ProposalNotFoundError):
                decide_action(str(uuid4()), "approved", "a" * 32)

    def test_invalid_decision_and_actor(self):
        with self.assertRaises(ValueError):
            self.decide("executed")
        with self.assertRaises(ValueError):
            self.decide("approved", "")

    def test_integrity_error_rolls_back(self):
        self.conn.execute(
            "UPDATE action_approvals SET decision='approved'"
        )
        self.conn.commit()
        with self.assertRaises(ApprovalIntegrityError):
            self.decide("approved")
        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "pending",
        )
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            0,
        )

    def test_approve_scope_is_registered(self):
        self.assertEqual(
            ALLOWED_SCOPES,
            frozenset({"read", "analyze", "approve"}),
        )


if __name__ == "__main__":
    unittest.main()
PY
chown root:root tests/test_action_approval.py
chmod 0644 tests/test_action_approval.py

echo
echo "===== 4. TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 6. FILE METADATA AND HASHES ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py
sha256sum \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py

echo
echo "===== 7. ROUTER AND SCOPE ====="
grep -n 'ALLOWED_SCOPES' app/services/api_tokens.py
grep -n -E 'approvals_router|include_router' app/main.py

echo
echo "===== 8. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

echo
echo "APPROVAL_IMPLEMENTATION_VERIFICATION_COMPLETE"
ROOT
