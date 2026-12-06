runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B - <<'PY'
import sys
import asyncio

sys.path.insert(0, "/opt/ai-defense-manager")

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.services.ai_analysis import analyze_events

async def main():
    event = SecurityEvent(
        source="internal",
        severity="high",
        event_category="authentication",
        event_summary="Repeated failed SSH login attempts detected from an external address.",
        source_ip="8.8.8.8",
        rule_id="TEST-001",
        rule_description="Synthetic test event",
    )

    request = AIAnalysisRequest(events=[event])
    proposal = await analyze_events(request)

    print("ANALYSIS_OK")
    print(proposal.model_dump_json(indent=2))

asyncio.run(main())
PY
