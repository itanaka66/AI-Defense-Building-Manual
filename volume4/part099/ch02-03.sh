# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 2: Running a Real LLM
# Section: 2.3 Running from Analysis to Report
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  AIDM_OLLAMA_BASE_URL="http://192.168.0.180:11434/" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import os
import pathlib
import sys
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
expected_db = shadow / "data" / "ai-defense-shadow.db"
assert pathlib.Path(DB_PATH).resolve() == expected_db.resolve()

from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent

now = datetime.now(timezone.utc)
events = [
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now,
        severity="high",
        rule_id="SHADOW-INTEGRATION-001",
        agent_id="shadow-integration-agent",
        agent_name="shadow-integration",
        event_category="authentication",
        event_summary=(
            "Synthetic event 1: repeated failed authentication attempts "
            "from a test account."
        ),
    ),
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now + timedelta(seconds=30),
        severity="high",
        rule_id="SHADOW-INTEGRATION-002",
        agent_id="shadow-integration-agent",
        agent_name="shadow-integration",
        event_category="authentication",
        event_summary=(
            "Synthetic event 2: another failed authentication attempt "
            "in the same isolated test scenario."
        ),
    ),
]

request = AIAnalysisRequest(events=events, requested_language="ja")

async def main():
    result = await SecurityAnalysisOrchestrator().analyze(request)

    assert result.report is not None
    assert set(result.proposal.evidence_event_ids).issubset(
        {event.event_id for event in events}
    )
    assert result.report.event_count == len(events)

    print("ORCHESTRATOR: PASS")
    print("CORRELATION_CLUSTER_COUNT:", len(result.correlation.clusters))
    print("CORRELATED_EVENT_COUNT:", sum(
        len(cluster.event_ids) for cluster in result.correlation.clusters
    ))
    print("UNCORRELATED_EVENT_COUNT:", len(
        result.correlation.uncorrelated_event_ids
    ))
    print("PROPOSAL_SEVERITY:", result.proposal.severity)
    print("PROPOSAL_CONFIDENCE:", result.proposal.confidence)
    print("PROPOSAL_ACTION:", result.proposal.recommended_action.value)
    print("EVIDENCE_ID_COUNT:", len(result.proposal.evidence_event_ids))
    print("POLICY_ALLOWED:", result.policy_decision.allowed)
    print("POLICY_REASON:", result.policy_decision.reason)
    print("ACTION_PROPOSAL_CREATED:", (
        result.policy_decision.action_proposal is not None
    ))
    if result.policy_decision.action_proposal is not None:
        print("ACTION_APPROVAL_STATUS:",
              result.policy_decision.action_proposal.approval_status.value)
        print("ACTION_REQUIRES_HUMAN_APPROVAL:",
              result.policy_decision.action_proposal.requires_human_approval)
    print("REPORT_LANGUAGE:", result.report.requested_language)
    print("REPORT_SEVERITY:", result.report.severity)
    print("REPORT_EVENT_COUNT:", result.report.event_count)
    print("REPORT_SUMMARY:", result.report.summary[:500])
    print("DATABASE_WRITE: NOT INVOKED")
    print("ACTION_EXECUTION: NOT INVOKED")
    print("NOTIFICATION: NOT INVOKED")

asyncio.run(main())
PY
