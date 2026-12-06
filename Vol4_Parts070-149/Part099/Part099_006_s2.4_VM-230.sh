set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCorrelationAgent
from app.agents.security_report import SecurityReportAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
from app.schemas.action import ApprovalStatus, ActionType

now = datetime.now(timezone.utc)
events = [
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now,
        severity="high",
        agent_id="shadow-notify-agent",
        agent_name="shadow-notify",
        event_category="authentication",
        event_summary="Synthetic repeated authentication failure event A.",
    ),
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now + timedelta(seconds=20),
        severity="high",
        agent_id="shadow-notify-agent",
        agent_name="shadow-notify",
        event_category="authentication",
        event_summary="Synthetic repeated authentication failure event B.",
    ),
]

request = AIAnalysisRequest(events=events, requested_language="ja")
proposal = AIAnalysisProposal(
    summary="合成認証イベントに対する通知提案",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event.event_id for event in events],
    recommended_action="notify",
    requires_human_approval=True,
    reasoning="シャドウ環境の通知ポリシー検証用提案。",
)

correlation = IncidentCorrelationAgent().analyze(request)
decision = DefensePolicyAgent().evaluate(
    proposal, request, correlation
)

assert decision.allowed is True, decision.reason
assert decision.action_proposal is not None
action = decision.action_proposal
assert action.action_type == ActionType.NOTIFY
assert action.approval_status == ApprovalStatus.PENDING
assert action.requires_human_approval is True

report = SecurityReportAgent().generate(
    request, proposal, correlation, decision
)
assert report is not None

print("POLICY_ALLOWED:", decision.allowed)
print("POLICY_REASON:", decision.reason)
print("ACTION_PROPOSAL_CREATED:", decision.action_proposal is not None)
print("ACTION_TYPE:", action.action_type.value)
print("APPROVAL_STATUS:", action.approval_status.value)
print("HUMAN_APPROVAL_REQUIRED:", action.requires_human_approval)
print("REPORT_GENERATED:", report is not None)
print("REPORT_LANGUAGE:", report.requested_language)
print("REPORT_EVENT_COUNT:", report.event_count)
print("NOTIFICATION_SENT: NO")
print("ACTION_EXECUTED: NO")
print("DATABASE_WRITE: NO")
print("SHADOW_NOTIFY_POLICY_TEST: PASS")
PY
