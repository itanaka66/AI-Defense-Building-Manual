# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 2: Adding LLM Output Masking and the Approval Policy
# Section: 2.3 Edges of the Approval Policy (5 Cases)
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== VM230: APPROVAL POLICY BOUNDARY TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from contextlib import contextmanager
from uuid import uuid4

from pydantic import ValidationError

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.services import analysis_history

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    print(f"{name}={'PASS' if condition else 'FAIL'}")
    if condition:
        passed += 1
    else:
        failed += 1

request = AIAnalysisRequest(events=[
    {
        "source": "wazuh",
        "observed_at": "2026-11-23T12:00:00Z",
        "severity": "high",
        "rule_id": "5710",
        "event_category": "authentication",
        "event_summary": "Synthetic event one",
    },
    {
        "source": "wazuh",
        "observed_at": "2026-11-23T12:01:00Z",
        "severity": "high",
        "rule_id": "5711",
        "event_category": "authentication",
        "event_summary": "Synthetic event two",
    },
])

captured = []

class FakeConnection:
    def execute(self, sql, params=()):
        captured.append((sql, params))
        return self

@contextmanager
def fake_connection():
    yield FakeConnection()

original_connection = analysis_history._connection
analysis_history._connection = fake_connection

try:
    no_action = AIAnalysisProposal(
        summary="No action required",
        severity="low",
        confidence=0.95,
        evidence_event_ids=[request.events[0].event_id],
        recommended_action=RecommendedAction("no_action"),
        requires_human_approval=True,
        reasoning="Synthetic no-action test",
    )

    captured.clear()
    analysis_history.save_analysis(request, no_action)

    proposal_row = next(
        p for s, p in captured if "INSERT INTO action_proposals" in s
    )
    approval_row = next(
        p for s, p in captured if "INSERT INTO action_approvals" in s
    )

    check(
        "NO_ACTION_FORCES_APPROVAL_NOT_REQUIRED",
        proposal_row[5] == 0
        and proposal_row[6] == "not_required"
        and approval_row[2] == "not_required",
    )

    valid_block = AIAnalysisProposal(
        summary="Synthetic public IP block proposal",
        severity="critical",
        confidence=0.99,
        evidence_event_ids=[
            request.events[0].event_id,
            request.events[1].event_id,
        ],
        recommended_action=RecommendedAction("temporary_block_ip"),
        target_ip="8.8.8.8",
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="Synthetic test only",
    )

    captured.clear()
    analysis_history.save_analysis(request, valid_block)

    proposal_row = next(
        p for s, p in captured if "INSERT INTO action_proposals" in s
    )
    approval_row = next(
        p for s, p in captured if "INSERT INTO action_approvals" in s
    )

    check(
        "PUBLIC_IP_BLOCK_REQUIRES_PENDING_APPROVAL",
        proposal_row[5] == 1
        and proposal_row[6] == "pending"
        and approval_row[2] == "pending",
    )

    try:
        AIAnalysisProposal(
            summary="Invalid block without approval",
            severity="critical",
            confidence=0.99,
            evidence_event_ids=[
                request.events[0].event_id,
                request.events[1].event_id,
            ],
            recommended_action=RecommendedAction("temporary_block_ip"),
            target_ip="8.8.8.8",
            ttl_seconds=300,
            requires_human_approval=False,
            reasoning="Synthetic invalid test",
        )
        approval_false_rejected = False
    except ValidationError:
        approval_false_rejected = True

    check(
        "BLOCK_REJECTS_MISSING_HUMAN_APPROVAL",
        approval_false_rejected,
    )

    try:
        AIAnalysisProposal(
            summary="Invalid private IP block",
            severity="critical",
            confidence=0.99,
            evidence_event_ids=[
                request.events[0].event_id,
                request.events[1].event_id,
            ],
            recommended_action=RecommendedAction("temporary_block_ip"),
            target_ip="192.168.0.10",
            ttl_seconds=300,
            requires_human_approval=True,
            reasoning="Synthetic invalid test",
        )
        private_ip_rejected = False
    except ValidationError:
        private_ip_rejected = True

    check(
        "BLOCK_REJECTS_PRIVATE_IP",
        private_ip_rejected,
    )

    try:
        AIAnalysisProposal(
            summary="Invalid block with one evidence",
            severity="critical",
            confidence=0.99,
            evidence_event_ids=[request.events[0].event_id],
            recommended_action=RecommendedAction("temporary_block_ip"),
            target_ip="8.8.8.8",
            ttl_seconds=300,
            requires_human_approval=True,
            reasoning="Synthetic invalid test",
        )
        single_evidence_rejected = False
    except ValidationError:
        single_evidence_rejected = True

    check(
        "BLOCK_REJECTS_SINGLE_EVIDENCE",
        single_evidence_rejected,
    )

finally:
    analysis_history._connection = original_connection

print()
print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("REAL_DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
print("LIVE_WAZUH_ACCESSED=NO")
print("SERVICE_RESTARTED=NO")
PY
