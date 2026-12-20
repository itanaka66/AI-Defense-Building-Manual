# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.4 Checking by Running It (Mock)
# Run on: ai-defense-manager VM 230 (root)
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import asyncio
import json
from datetime import datetime, timezone
from uuid import uuid4

import httpx

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.services import ai_analysis


event_id = uuid4()

request = AIAnalysisRequest(
    events=[
        SecurityEvent(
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
            event_category="authentication",
            event_summary="Repeated authentication failures",
        )
    ],
    analysis_context="PRIVATE_ANALYSIS_CONTEXT",
    requested_language="ja",
)

captured = {}


class MockResponse:
    def raise_for_status(self):
        pass

    def json(self):
        return {
            "message": {
                "content": json.dumps({
                    "summary": "Authentication failure events detected",
                    "severity": "high",
                    "confidence": 0.9,
                    "evidence_event_ids": [str(event_id)],
                    "recommended_action": "human_review",
                    "target_ip": None,
                    "ttl_seconds": None,
                    "requires_human_approval": True,
                    "reasoning": "Needs review",
                })
            }
        }


class MockAsyncClient:
    def __init__(self, *args, **kwargs):
        pass

    async def __aenter__(self):
        return self

    async def __aexit__(self, *args):
        pass

    async def post(self, url, json):
        captured["url"] = url
        captured["payload"] = json
        return MockResponse()


async def main():
    original_client = ai_analysis.httpx.AsyncClient
    ai_analysis.httpx.AsyncClient = MockAsyncClient
    try:
        proposal = await ai_analysis.analyze_events(request)
    finally:
        ai_analysis.httpx.AsyncClient = original_client

    payload = captured["payload"]
    user_content = next(
        message["content"]
        for message in payload["messages"]
        if message["role"] == "user"
    )
    sent = json.loads(user_content)

    expected_fields = {
        "event_id",
        "observed_at",
        "severity",
        "rule_id",
        "event_category",
        "event_summary",
    }

    assert set(sent) == {"requested_language", "events"}
    assert set(sent["events"][0]) == expected_fields
    assert sent["events"][0]["event_id"] == str(event_id)
    assert sent["requested_language"] == "ja"

    serialized = json.dumps(sent, ensure_ascii=False)
    for secret in (
        "PRIVATE_RULE_DESCRIPTION",
        "PRIVATE_AGENT_ID",
        "PRIVATE_AGENT_NAME",
        "PRIVATE_ANALYSIS_CONTEXT",
        "203.0.113.10",
        "198.51.100.20",
    ):
        assert secret not in serialized, f"Excluded value leaked: {secret}"

    assert proposal.evidence_event_ids == [event_id]

    print("MOCK_HTTP_CALL: OK")
    print("SENT_EVENT_FIELDS:", ", ".join(sorted(sent["events"][0])))
    print("SENSITIVE_FIELD_EXCLUSION: OK")
    print("PROPOSAL_VALIDATION: OK")
    print("LLM_PAYLOAD_RUNTIME_TEST: OK")


asyncio.run(main())
PY
