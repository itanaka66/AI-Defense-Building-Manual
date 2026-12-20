# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.8 Tests of the Content Sent (Mock)
# Run on: ai-defense-manager VM 230 (root)
# Script 15 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import asyncio
import json
from datetime import datetime, timezone
from uuid import uuid4
from unittest.mock import patch

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.services.ai_analysis import analyze_events


event_id = uuid4()

event = SecurityEvent(
    event_id=event_id,
    source="wazuh",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    rule_id="5710",
    rule_description="PRIVATE_RULE_DESCRIPTION",
    source_ip="203.0.113.10",
    destination_ip="198.51.100.20",
    agent_id="PRIVATE_AGENT_ID",
    agent_name="PRIVATE_AGENT_NAME",
    event_category="remote_access",
    event_summary=(
        "SSH login failed password=hunter2 "
        "user@example.com from 203.0.113.10"
    ),
)

request = AIAnalysisRequest(
    events=[event],
    analysis_context="PRIVATE_ANALYSIS_CONTEXT",
    requested_language="ja",
)

captured = {}

class FakeResponse:
    def raise_for_status(self):
        pass

    def json(self):
        return {
            "message": {
                "content": json.dumps({
                    "summary": "SSH authentication failure",
                    "severity": "high",
                    "confidence": 0.9,
                    "evidence_event_ids": [str(event_id)],
                    "recommended_action": "monitor",
                    "target_ip": None,
                    "ttl_seconds": None,
                    "requires_human_approval": True,
                    "reasoning": "Authentication failure detected",
                })
            }
        }


class FakeClient:
    def __init__(self, *args, **kwargs):
        pass

    async def __aenter__(self):
        return self

    async def __aexit__(self, *args):
        pass

    async def post(self, url, json):
        captured["url"] = url
        captured["payload"] = json
        return FakeResponse()


async def main():
    with patch("app.services.ai_analysis.httpx.AsyncClient", FakeClient):
        proposal = await analyze_events(request)

    assert proposal.recommended_action.value == "monitor"

    user_content = captured["payload"]["messages"][1]["content"]
    sent = json.loads(user_content)
    sent_event = sent["events"][0]

    expected_fields = {
        "event_id",
        "observed_at",
        "severity",
        "rule_id",
        "event_category",
        "event_summary",
    }
    assert set(sent_event) == expected_fields

    summary = sent_event["event_summary"]
    assert "[REDACTED_SECRET]" in summary
    assert "[REDACTED_EMAIL]" in summary
    assert "[REDACTED_IP]" in summary

    serialized = json.dumps(sent, ensure_ascii=False)
    forbidden = [
        "PRIVATE_RULE_DESCRIPTION",
        "PRIVATE_AGENT_ID",
        "PRIVATE_AGENT_NAME",
        "PRIVATE_ANALYSIS_CONTEXT",
        "203.0.113.10",
        "198.51.100.20",
        "hunter2",
        "user@example.com",
    ]
    for value in forbidden:
        assert value not in serialized, f"Sensitive value leaked: {value}"

    print("MOCK_HTTP_CALL: OK")
    print("LLM_EVENT_FIELDS: ", ", ".join(sorted(sent_event)))
    print("SECRET_REDACTION: OK")
    print("PRIVATE_FIELD_EXCLUSION: OK")
    print("PROPOSAL_VALIDATION: OK")
    print("LLM_PAYLOAD_RUNTIME_TEST: OK")


asyncio.run(main())
PY
