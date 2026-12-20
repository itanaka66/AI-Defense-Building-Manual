# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 3: Analyzing Real Events Once
# Section: 3.2 Analyzing
# Run on: VM 230
# Script 2 of chapter 3 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import asyncio
from collections import Counter

from app.schemas.analysis import AIAnalysisRequest
from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    print("===== LIVE AI ANALYSIS: ONE RUN =====")

    events = await fetch_wazuh_events(limit=20, since_minutes=60)
    if not events:
        print("RESULT=NO_EVENTS")
        return

    request = AIAnalysisRequest(
        events=events,
        requested_language="ja",
        analysis_context="Analyze the recent Wazuh security events."
    )

    print(f"INPUT_EVENT_COUNT={len(events)}")
    print(f"INPUT_SEVERITIES={dict(Counter(e.severity for e in events))}")

    result = await SecurityAnalysisOrchestrator().analyze(request)

    proposal = result.proposal
    policy = result.policy_decision
    correlation = result.correlation

    print()
    print("===== AI PROPOSAL =====")
    print(f"SUMMARY_LENGTH={len(proposal.summary)}")
    print(f"SEVERITY={proposal.severity}")
    print(f"CONFIDENCE={proposal.confidence}")
    print(f"RECOMMENDED_ACTION={proposal.recommended_action.value}")
    print(f"EVIDENCE_COUNT={len(proposal.evidence_event_ids)}")
    print(f"REQUIRES_HUMAN_APPROVAL={proposal.requires_human_approval}")

    print()
    print("===== INCIDENT CORRELATION =====")
    print(f"CLUSTER_COUNT={len(correlation.clusters)}")
    print(f"UNCORRELATED_EVENT_COUNT={len(correlation.uncorrelated_event_ids)}")
    print(f"CLUSTER_SIZES={[len(c.event_ids) for c in correlation.clusters]}")

    print()
    print("===== DEFENSE POLICY =====")
    print(f"POLICY_ALLOWED={policy.allowed}")
    print(f"POLICY_REASON={policy.reason}")
    print(f"ACTION_PROPOSAL_CREATED={policy.action_proposal is not None}")

    print()
    print("===== EXECUTION SAFETY =====")
    print("DATABASE_SAVE=NOT_PERFORMED")
    print("DEFENSIVE_ACTION=NOT_EXECUTED")
    print("API_ENDPOINT=NOT_CALLED")
    print("RESULT=SUCCESS")

asyncio.run(main())
PY
