# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.6 Creating a Report and Converting It to JSON
# Run on: VM 230
# Script 12 of chapter 3 in this part

cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
from datetime import datetime, timezone
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_report import SecurityReportAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.schemas.security_analysis_response import SecurityAnalysisResponse

event_id = uuid4()
event = SecurityEvent(
    event_id=event_id,
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="Synthetic integration test",
)
request = AIAnalysisRequest(events=[event], requested_language="ja")
proposal = AIAnalysisProposal(
    summary="Analysis for integration test",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NO_ACTION,
    reasoning="Verification with synthetic events",
)
correlation = IncidentCorrelationResult(
    clusters=(),
    uncorrelated_event_ids=(event_id,),
)
policy = DefensePolicyDecision(
    allowed=True,
    reason="No action required",
    action_proposal=None,
)

report = SecurityReportAgent().generate(
    request, proposal, correlation, policy
)
payload = report.model_dump(mode="json")
encoded = report.model_dump_json()
decoded = json.loads(encoded)

assert decoded["event_count"] == 1
assert decoded["severity"] == "high"
assert decoded["requested_language"] == "ja"
assert decoded["evidence_event_ids"] == [str(event_id)]
assert payload["policy_allowed"] is True

print("REPORT_GENERATION: PASS")
print("JSON_SERIALIZATION: PASS")
print("JSON_ROUNDTRIP: PASS")
print("EVENT_COUNT:", decoded["event_count"])
print("SEVERITY:", decoded["severity"])
print("EVIDENCE_COUNT:", len(decoded["evidence_event_ids"]))
print("POLICY_ALLOWED:", decoded["policy_allowed"])
print("CHECK_COMPLETE")
PY
