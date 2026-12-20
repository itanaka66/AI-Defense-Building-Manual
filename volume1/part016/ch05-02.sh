# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 5: Checking Wazuh → Ollama → AI Analysis
# Section: 5.2 Connecting and Analyzing
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 5 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import asyncio
from app.schemas.analysis import AIAnalysisRequest
from app.services.wazuh_relay import fetch_wazuh_events
from app.services.ai_analysis import analyze_events

async def main():
    events = await fetch_wazuh_events(limit=5, since_minutes=60)
    if not events:
        raise RuntimeError("No Wazuh events available for analysis")

    request = AIAnalysisRequest(
        events=events,
        analysis_context="Analyze the recent security events retrieved from Wazuh. Do not treat them as executed operations; only propose defensive operations.",
        requested_language="ja",
    )

    print("INPUT_EVENT_COUNT:", len(events))
    proposal = await analyze_events(request)

    print("ANALYSIS_RESULT:")
    print("severity:", proposal.severity)
    print("confidence:", proposal.confidence)
    print("recommended_action:", proposal.recommended_action.value)
    print("requires_human_approval:", proposal.requires_human_approval)
    print("evidence_event_count:", len(proposal.evidence_event_ids))
    print("target_ip:", proposal.target_ip)
    print("ttl_seconds:", proposal.ttl_seconds)
    print("summary:", proposal.summary)
    print("reasoning:", proposal.reasoning)
    print("WAZUH_TO_AI_ANALYSIS_OK")

asyncio.run(main())
PY
