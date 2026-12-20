# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 3: Saving History and the Response Schema (Stage 1)
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager

cd "$ROOT"

echo "===== PHASE 1: RESPONSE SCHEMA ====="
cat > app/schemas/security_analysis_response.py <<'PY'
from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict

from app.schemas.action import ActionProposal
from app.schemas.analysis_proposal import AIAnalysisProposal


class IncidentClusterResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    agent_id: str
    event_category: str
    event_ids: tuple[UUID, ...]
    started_at: datetime
    ended_at: datetime


class IncidentCorrelationResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    clusters: tuple[IncidentClusterResponse, ...]
    uncorrelated_event_ids: tuple[UUID, ...]


class DefensePolicyDecisionResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    allowed: bool
    reason: str
    action_proposal: ActionProposal | None = None


class SecurityAnalysisResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResponse
    policy_decision: DefensePolicyDecisionResponse
PY

echo "===== PHASE 1: POLICY-AWARE HISTORY SAVE ====="
python3 - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

source = source.replace(
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n",
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n"
    "from app.agents.defense_policy import DefensePolicyDecision\n"
    "from app.schemas.action import ActionProposal\n",
)

start = source.index("def save_analysis(")
source = source[:start] + '''def save_analysis(
    request: AIAnalysisRequest,
    proposal: AIAnalysisProposal,
    policy_decision: DefensePolicyDecision,
) -> str:
    event_ids = {event.event_id for event in request.events}

    if not set(proposal.evidence_event_ids).issubset(event_ids):
        raise ValueError("Proposal contains unknown evidence event IDs")

    if not isinstance(policy_decision, DefensePolicyDecision):
        raise TypeError("A server policy decision is required")

    is_no_action = proposal.recommended_action.value == "no_action"
    action_proposal = policy_decision.action_proposal

    if is_no_action:
        if not policy_decision.allowed or action_proposal is not None:
            raise ValueError("NO_ACTION must not produce a rejected or executable action")
    elif policy_decision.allowed:
        if not isinstance(action_proposal, ActionProposal):
            raise ValueError("An allowed action requires a server-generated action proposal")
        if action_proposal.source_analysis_id != request.request_id:
            raise ValueError("Action proposal references a different analysis request")
        if action_proposal.action_type.value != proposal.recommended_action.value:
            raise ValueError("Action proposal type does not match the AI recommendation")
        if not set(action_proposal.evidence_event_ids).issubset(event_ids):
            raise ValueError("Action proposal contains unknown evidence event IDs")
        if not action_proposal.requires_human_approval:
            raise ValueError("Human approval is mandatory for every action")
    elif action_proposal is not None:
        raise ValueError("A rejected policy decision cannot contain an executable action")

    run_id = str(uuid4())
    proposal_id = str(uuid4())
    now = datetime.now(timezone.utc).isoformat()

    safe_summary = sanitize_analysis_text(proposal.summary, 2000)
    safe_reasoning = sanitize_analysis_text(proposal.reasoning, 4000)

    if is_no_action:
        proposal_status = "not_required"
        approval_decision = "not_required"
        requires_approval = 0
    elif policy_decision.allowed:
        proposal_status = "pending"
        approval_decision = "pending"
        requires_approval = 1
    else:
        proposal_status = "rejected"
        approval_decision = "rejected"
        requires_approval = 1

    # For accepted actions, persist only the server-generated ActionProposal.
    # For rejected recommendations, persist a non-executable rejected record.
    if action_proposal is not None:
        action_type = action_proposal.action_type.value
        target_ip = action_proposal.target_ip
        ttl_seconds = action_proposal.ttl_seconds
    else:
        action_type = proposal.recommended_action.value
        target_ip = None if is_no_action else proposal.target_ip
        ttl_seconds = None if is_no_action else proposal.ttl_seconds

    with _connection() as conn:
        conn.execute("BEGIN IMMEDIATE")

        conn.execute(
            """
            INSERT INTO analysis_runs (
                run_id, request_id, created_at, severity, confidence, summary,
                recommended_action, reasoning, evidence_count, status
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'completed')
            """,
            (
                run_id,
                str(request.request_id),
                now,
                proposal.severity,
                proposal.confidence,
                safe_summary,
                proposal.recommended_action.value,
                safe_reasoning,
                len(request.events),
            ),
        )

        for event in request.events:
            conn.execute(
                """
                INSERT INTO analysis_evidence (
                    run_id, event_id, source, observed_at,
                    severity, rule_id, event_summary
                ) VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    run_id,
                    str(event.event_id),
                    event.source,
                    event.observed_at.isoformat(),
                    event.severity,
                    event.rule_id,
                    sanitize_event_summary(event.event_summary),
                ),
            )

        conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, run_id, action_type, target_ip,
                ttl_seconds, requires_human_approval,
                status, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                proposal_id,
                run_id,
                action_type,
                target_ip,
                ttl_seconds,
                requires_approval,
                proposal_status,
                now,
            ),
        )

        conn.execute(
            """
            INSERT INTO action_approvals (
                approval_id, proposal_id, decision
            ) VALUES (?, ?, ?)
            """,
            (
                str(uuid4()),
                proposal_id,
                approval_decision,
            ),
        )

        conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES (?, 'ai-defense-manager', 'analysis_created',
                      'analysis_run', ?)
            """,
            (now, run_id),
        )

    return run_id
'''
path.write_text(source)
PY

echo "===== PHASE 1: HISTORY POLICY TESTS ====="
cat > tests/test_analysis_history_policy.py <<'PY'
import sqlite3
import unittest
from contextlib import contextmanager
from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import patch
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis_proposal import RecommendedAction
from app.services.analysis_history import SCHEMA, save_analysis


class TestAnalysisHistoryPolicy(unittest.TestCase):
    def setUp(self):
        self.request_id = uuid4()
        self.event_id = uuid4()
        self.event = SimpleNamespace(
            event_id=self.event_id,
            source="internal",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="test-rule",
            event_summary="test event",
        )
        self.request = SimpleNamespace(
            request_id=self.request_id,
            events=[self.event],
        )
        self.proposal = SimpleNamespace(
            summary="test summary",
            severity="high",
            confidence=0.95,
            recommended_action=RecommendedAction.NOTIFY,
            reasoning="test reasoning",
            evidence_event_ids=[self.event_id],
            target_ip=None,
            ttl_seconds=None,
        )

        self.connection = sqlite3.connect(":memory:")
        self.connection.row_factory = sqlite3.Row
        self.connection.execute("PRAGMA foreign_keys = ON")
        self.connection.executescript(SCHEMA)

        @contextmanager
        def fake_connection():
            try:
                with self.connection:
                    yield self.connection
            except Exception:
                raise

        self.connection_context = fake_connection

    def tearDown(self):
        self.connection.close()

    def rows(self, table):
        return self.connection.execute(
            f"SELECT * FROM {table}"
        ).fetchall()

    def test_allowed_action_is_saved_pending_with_human_approval(self):
        action = ActionProposal(
            source_analysis_id=self.request_id,
            action_type=ActionType.NOTIFY,
            evidence_event_ids=[self.event_id],
            requires_human_approval=True,
        )
        decision = DefensePolicyDecision(
            allowed=True,
            reason="Policy allows notification",
            action_proposal=action,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            run_id = save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]
        self.assertEqual(proposal["run_id"], run_id)
        self.assertEqual(proposal["status"], "pending")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "pending")

    def test_rejected_action_is_never_saved_as_pending(self):
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected this action",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]
        self.assertEqual(proposal["status"], "rejected")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "rejected")

    def test_no_action_is_saved_as_not_required(self):
        self.proposal.recommended_action = RecommendedAction.NO_ACTION
        self.proposal.target_ip = None
        self.proposal.ttl_seconds = None
        decision = DefensePolicyDecision(
            allowed=True,
            reason="No action required",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]
        self.assertEqual(proposal["status"], "not_required")
        self.assertEqual(proposal["requires_human_approval"], 0)
        self.assertEqual(approval["decision"], "not_required")

    def test_allowed_action_without_server_proposal_is_rejected(self):
        decision = DefensePolicyDecision(
            allowed=True,
            reason="Invalid decision",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            with self.assertRaises(ValueError):
                save_analysis(self.request, self.proposal, decision)

        self.assertEqual(self.rows("analysis_runs"), [])
        self.assertEqual(self.rows("action_proposals"), [])

    def test_rejected_decision_cannot_carry_executable_action(self):
        action = ActionProposal(
            source_analysis_id=self.request_id,
            action_type=ActionType.NOTIFY,
            evidence_event_ids=[self.event_id],
            requires_human_approval=True,
        )
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Rejected",
            action_proposal=action,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            with self.assertRaises(ValueError):
                save_analysis(self.request, self.proposal, decision)

        self.assertEqual(self.rows("analysis_runs"), [])


if __name__ == "__main__":
    unittest.main()
PY

echo "===== PHASE 1: STATIC CHECKS ====="
python3 -m py_compile \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  tests/test_analysis_history_policy.py

echo "===== PHASE 1: NEW TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_analysis_history_policy -v

echo "===== PHASE 1: FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  tests/test_analysis_history_policy.py

echo "PHASE_1_COMPLETE"
