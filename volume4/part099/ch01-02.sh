# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 1: Rechecking the Fifth Agent
# Section: 1.2 Error Cases
# Run on: VM 230
# Script 2 of chapter 1 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
import os
import pathlib
from dataclasses import replace
from datetime import datetime, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

main_module = importlib.import_module("app.main")
assert pathlib.Path(main_module.__file__).resolve().is_relative_to(shadow)

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import (
    IncidentCluster,
    IncidentCorrelationResult,
)
from app.agents.security_report import SecurityReportAgent, SecurityReportError
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

event_id = uuid4()
event = SecurityEvent(
    event_id=event_id,
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="shadow negative test",
)
request = AIAnalysisRequest(events=[event], requested_language="ja")
proposal = AIAnalysisProposal(
    summary="Error case test",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NO_ACTION,
    reasoning="Error case test",
)
correlation = IncidentCorrelationResult(
    clusters=(),
    uncorrelated_event_ids=(event_id,),
)
policy = DefensePolicyDecision(
    allowed=True,
    reason="no action required",
    action_proposal=None,
)
agent = SecurityReportAgent()

def must_reject(name, req=request, prop=proposal, corr=correlation, pol=policy):
    try:
        agent.generate(req, prop, corr, pol)
    except SecurityReportError:
        print(name + ": PASS")
        return
    raise AssertionError(name + ": expected SecurityReportError")

# 1. Duplicate event IDs inside correlation clusters.
cluster_duplicate = IncidentCluster(
    agent_id="agent-x",
    event_category="authentication",
    event_ids=(event_id, event_id),
    started_at=event.observed_at,
    ended_at=event.observed_at,
)
must_reject(
    "DUPLICATE_CORRELATED_EVENT_IDS",
    corr=IncidentCorrelationResult(
        clusters=(cluster_duplicate,),
        uncorrelated_event_ids=(),
    ),
)

# 2. Unknown event ID in correlation.
unknown_id = uuid4()
cluster_unknown = replace(cluster_duplicate, event_ids=(unknown_id,))
must_reject(
    "UNKNOWN_CORRELATED_EVENT_ID",
    corr=IncidentCorrelationResult(
        clusters=(cluster_unknown,),
        uncorrelated_event_ids=(),
    ),
)

# 3. Incomplete correlation coverage.
must_reject(
    "INCOMPLETE_CORRELATION_COVERAGE",
    corr=IncidentCorrelationResult(clusters=(), uncorrelated_event_ids=()),
)

# 4. Duplicate uncorrelated event IDs.
must_reject(
    "DUPLICATE_UNCORRELATED_EVENT_IDS",
    corr=IncidentCorrelationResult(
        clusters=(),
        uncorrelated_event_ids=(event_id, event_id),
    ),
)

# 5. Duplicate event IDs in request.
must_reject(
    "DUPLICATE_REQUEST_EVENT_IDS",
    req=request.model_copy(update={"events": [event, event]}),
)

# 6. Duplicate evidence IDs.
must_reject(
    "DUPLICATE_EVIDENCE_EVENT_IDS",
    prop=proposal.model_copy(
        update={"evidence_event_ids": [event_id, event_id]}
    ),
)

# 7. Allowed non-NO_ACTION proposal without server action proposal.
notify = proposal.model_copy(
    update={"recommended_action": RecommendedAction.NOTIFY}
)
must_reject(
    "ALLOWED_ACTION_WITHOUT_POLICY_PROPOSAL",
    prop=notify,
)

# 8. Rejected policy decision containing an action proposal.
action = ActionProposal(
    source_analysis_id=request.request_id,
    action_type=ActionType.NOTIFY,
    evidence_event_ids=[event_id],
)
must_reject(
    "REJECTED_POLICY_WITH_ACTION_PROPOSAL",
    pol=DefensePolicyDecision(
        allowed=False,
        reason="rejected for negative test",
        action_proposal=action,
    ),
)

print("NEGATIVE_CASES: 8")
print("SECURITY_REPORT_NEGATIVE_TESTS: PASS")
PY
