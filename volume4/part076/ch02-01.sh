# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 2: Building Approve and Reject
# Section: 2.1 Creating the Approval Service and API
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

# 1. Transactional approval service
cat > app/services/action_approval.py <<'PY'
from datetime import datetime, timezone

from app.services.analysis_history import _connection


class ProposalNotFoundError(LookupError):
    pass


class DecisionConflictError(ValueError):
    pass


class ApprovalIntegrityError(RuntimeError):
    pass


def decide_action(proposal_id: str, decision: str, actor: str) -> dict:
    if decision not in {"approved", "rejected"}:
        raise ValueError("Invalid approval decision")
    if not isinstance(actor, str) or not actor or len(actor) > 128:
        raise ValueError("Invalid actor")

    now = datetime.now(timezone.utc).isoformat()

    with _connection() as conn:
        conn.execute("BEGIN IMMEDIATE")

        proposal = conn.execute(
            "SELECT status FROM action_proposals WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        if proposal is None:
            raise ProposalNotFoundError()

        if proposal["status"] != "pending":
            raise DecisionConflictError()

        approval = conn.execute(
            "SELECT decision FROM action_approvals WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        if approval is None or approval["decision"] != "pending":
            raise ApprovalIntegrityError()

        updated = conn.execute(
            """UPDATE action_proposals SET status = ?
               WHERE proposal_id = ? AND status = 'pending'""",
            (decision, proposal_id),
        )
        if updated.rowcount != 1:
            raise DecisionConflictError()

        updated = conn.execute(
            """UPDATE action_approvals
               SET decision = ?, decided_by = ?, decided_at = ?
               WHERE proposal_id = ? AND decision = 'pending'""",
            (decision, actor, now, proposal_id),
        )
        if updated.rowcount != 1:
            raise ApprovalIntegrityError()

        conn.execute(
            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id)
               VALUES (?, ?, ?, 'action_proposal', ?)""",
            (now, actor, f"action_{decision}", proposal_id),
        )

    return {
        "proposal_id": proposal_id,
        "decision": decision,
        "decided_by": actor,
        "decided_at": now,
    }
PY

# 2. Approval API
cat > app/api/approvals.py <<'PY'
import sqlite3
from uuid import UUID

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import BaseModel

from app.core.api_auth import require_scope
from app.services.action_approval import (
    ApprovalIntegrityError,
    DecisionConflictError,
    ProposalNotFoundError,
    decide_action,
)

router = APIRouter(prefix="/api/v1/approvals", tags=["Action Approvals"])


class ApprovalDecisionResponse(BaseModel):
    proposal_id: UUID
    decision: str
    decided_by: str
    decided_at: str


def _actor(authorization: str | None) -> str:
    if not authorization:
        raise HTTPException(status_code=401, detail="Bearer token required")

    scheme, separator, token = authorization.partition(" ")
    token_id, token_separator, _secret = token.partition(".")

    if (
        not separator
        or scheme.lower() != "bearer"
        or not token_separator
        or len(token_id) != 32
    ):
        raise HTTPException(status_code=401, detail="Invalid bearer authorization")

    return token_id


async def _decide(
    proposal_id: UUID,
    decision: str,
    authorization: str | None,
) -> ApprovalDecisionResponse:
    actor = _actor(authorization)

    try:
        result = decide_action(str(proposal_id), decision, actor)
    except ProposalNotFoundError as exc:
        raise HTTPException(status_code=404, detail="Action proposal not found") from exc
    except DecisionConflictError as exc:
        raise HTTPException(status_code=409, detail="Action proposal has already been decided") from exc
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(status_code=503, detail="Approval service unavailable") from exc
    except ApprovalIntegrityError as exc:
        raise HTTPException(status_code=500, detail="Approval record integrity failure") from exc

    return ApprovalDecisionResponse(**result)


@router.post(
    "/{proposal_id}/approve",
    response_model=ApprovalDecisionResponse,
    dependencies=[Depends(require_scope("approve"))],
)
async def approve_action(
    proposal_id: UUID,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "approved", authorization)


@router.post(
    "/{proposal_id}/reject",
    response_model=ApprovalDecisionResponse,
    dependencies=[Depends(require_scope("approve"))],
)
async def reject_action(
    proposal_id: UUID,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "rejected", authorization)
PY

# 3. Add dedicated token scope
python - <<'PY'
from pathlib import Path
p = Path("app/services/api_tokens.py")
s = p.read_text()
old = 'ALLOWED_SCOPES = frozenset({"read", "analyze"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve"})'
if old not in s and new not in s:
    raise SystemExit("Unexpected ALLOWED_SCOPES definition; no change made")
p.write_text(s.replace(old, new))
PY

# 4. Register router
python - <<'PY'
from pathlib import Path
p = Path("app/main.py")
s = p.read_text()

if "from app.api.approvals import router as approvals_router" not in s:
    anchor = "from app.api.analysis import router as analysis_router"
    if anchor not in s:
        raise SystemExit("Could not find analysis router import")
    s = s.replace(anchor, anchor + "\nfrom app.api.approvals import router as approvals_router")

if "app.include_router(approvals_router)" not in s:
    anchor = "app.include_router(analysis_router)"
    if anchor not in s:
        raise SystemExit("Could not find analysis router registration")
    s = s.replace(anchor, anchor + "\napp.include_router(approvals_router)")

p.write_text(s)
PY

# 5. In-memory tests; no production database access
cat > tests/test_action_approval.py <<'PY'
import sqlite3
import unittest
from contextlib import contextmanager
from unittest.mock import patch
from uuid import uuid4

from app.services.analysis_history import SCHEMA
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
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript(SCHEMA)

        self.proposal_id = str(uuid4())
        run_id = str(uuid4())

        self.conn.execute(
            """INSERT INTO analysis_runs
               (run_id, request_id, created_at, severity, confidence, summary,
                recommended_action, reasoning, evidence_count, status)
               VALUES (?, ?, ?, 'high', 0.95, 'test', 'notify', 'test', 1, 'completed')""",
            (run_id, str(uuid4()), "2026-11-27T00:00:00+00:00"),
        )
        self.conn.execute(
            """INSERT INTO action_proposals
               (proposal_id, run_id, action_type, requires_human_approval,
                status, created_at)
               VALUES (?, ?, 'notify', 1, 'pending', '2026-11-27T00:00:00+00:00')""",
            (self.proposal_id, run_id),
        )
        self.conn.execute(
            """INSERT INTO action_approvals (approval_id, proposal_id, decision)
               VALUES (?, ?, 'pending')""",
            (str(uuid4()), self.proposal_id),
        )
        self.conn.commit()

        @contextmanager
        def fake_connection():
            with self.conn:
                yield self.conn

        self.fake_connection = fake_connection

    def tearDown(self):
        self.conn.close()

    def call_decide(self, decision, actor="a" * 32):
        with patch(
            "app.services.action_approval._connection",
            self.fake_connection,
        ):
            return decide_action(self.proposal_id, decision, actor)

    def test_approve_updates_proposal_approval_and_audit(self):
        result = self.call_decide("approved")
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
        result = self.call_decide("rejected")
        self.assertEqual(result["decision"], "rejected")
        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "rejected",
        )

    def test_second_decision_is_rejected_without_second_audit(self):
        self.call_decide("approved")
        with self.assertRaises(DecisionConflictError):
            self.call_decide("rejected", "b" * 32)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_unknown_proposal_is_rejected(self):
        with patch("app.services.action_approval._connection", self.fake_connection):
            with self.assertRaises(ProposalNotFoundError):
                decide_action(str(uuid4()), "approved", "a" * 32)

    def test_invalid_decision_and_actor_are_rejected(self):
        with self.assertRaises(ValueError):
            self.call_decide("executed")
        with self.assertRaises(ValueError):
            self.call_decide("approved", "")

    def test_inconsistent_approval_rolls_back_proposal_update(self):
        self.conn.execute(
            "UPDATE action_approvals SET decision = 'approved'"
        )
        self.conn.commit()

        with self.assertRaises(ApprovalIntegrityError):
            self.call_decide("approved")

        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "pending",
        )

    def test_approve_scope_exists(self):
        self.assertIn("approve", ALLOWED_SCOPES)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== TARGETED APPROVAL TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_action_approval.py' -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py

echo
echo "===== ROUTER AND SCOPE REGISTRATION ====="
grep -n -E 'approvals_router|ALLOWED_SCOPES' \
  app/main.py app/services/api_tokens.py

echo
echo "===== SERVICE STATUS (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

echo
echo "APPROVAL_IMPLEMENTATION_TESTS_COMPLETE"
