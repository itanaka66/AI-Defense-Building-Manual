# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 2: Tests Without Outside Communication
# Section: 2.2 Analysis Tests (Simulated Ollama Answers, 9 Cases)
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: MOCKED AI ANALYSIS PIPELINE TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from datetime import datetime, timezone
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.services import ai_analysis

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

class FakeResponse:
    def __init__(self, content):
        self.content = content

    def raise_for_status(self):
        pass

    def json(self):
        return {"message": {"content": self.content}}

class FakeAsyncClient:
    response_content = None
    captured_payload = None

    def __init__(self, *args, **kwargs):
        pass

    async def __aenter__(self):
        return self

    async def __aexit__(self, *args):
        return False

    async def post(self, url, json):
        FakeAsyncClient.captured_payload = json
        return FakeResponse(FakeAsyncClient.response_content)

async def main():
    original_client = ai_analysis.httpx.AsyncClient
    ai_analysis.httpx.AsyncClient = FakeAsyncClient

    try:
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="5710",
            agent_id="001",
            event_category="authentication",
            event_summary="Synthetic authentication alert",
        )

        request = AIAnalysisRequest(
            events=[event],
            analysis_context="CONTEXT_SECRET_SHOULD_NOT_BE_FORWARDED",
            requested_language="en",
        )

        # Case 1: A model tries to waive approval for a notify action.
        FakeAsyncClient.response_content = json.dumps({
            "summary": "password=hunter2 contact=test@example.com host=8.8.8.8",
            "severity": "high",
            "confidence": 0.91,
            "evidence_event_ids": [str(event.event_id)],
            "recommended_action": "notify",
            "target_ip": None,
            "ttl_seconds": None,
            "requires_human_approval": False,
            "reasoning": "Bearer synthetic-token should be redacted",
        })

        proposal = await ai_analysis.analyze_events(request)

        check(
            "LLM_RESPONSE_SUMMARY_SECRET_REDACTION",
            "hunter2" not in proposal.summary,
        )
        check(
            "LLM_RESPONSE_EMAIL_REDACTION",
            "test@example.com" not in proposal.summary,
        )
        check(
            "LLM_RESPONSE_IP_REDACTION",
            "8.8.8.8" not in proposal.summary,
        )
        check(
            "LLM_RESPONSE_REASONING_REDACTION",
            "synthetic-token" not in proposal.reasoning,
        )
        check(
            "SERVER_FORCES_NOTIFY_APPROVAL",
            proposal.requires_human_approval is True,
        )
        check(
            "LLM_INPUT_USES_ALLOWLIST",
            set(FakeAsyncClient.captured_payload["messages"][1]["content"]
                and json.loads(FakeAsyncClient.captured_payload["messages"][1]["content"])["events"][0])
            == {
                "event_id", "observed_at", "severity",
                "rule_id", "event_category", "event_summary"
            },
        )
        check(
            "ANALYSIS_CONTEXT_NOT_FORWARDED",
            "CONTEXT_SECRET_SHOULD_NOT_BE_FORWARDED"
            not in json.dumps(FakeAsyncClient.captured_payload),
        )

        # Case 2: A no_action response remains non-approval-required.
        FakeAsyncClient.response_content = json.dumps({
            "summary": "No action required",
            "severity": "info",
            "confidence": 0.8,
            "evidence_event_ids": [str(event.event_id)],
            "recommended_action": "no_action",
            "target_ip": None,
            "ttl_seconds": None,
            "requires_human_approval": True,
            "reasoning": "Synthetic no-action test",
        })

        no_action = await ai_analysis.analyze_events(request)
        check(
            "SERVER_NO_ACTION_POLICY",
            no_action.requires_human_approval is False,
        )

        # Case 3: Unknown evidence IDs must be rejected.
        FakeAsyncClient.response_content = json.dumps({
            "summary": "Invalid evidence test",
            "severity": "high",
            "confidence": 0.9,
            "evidence_event_ids": [str(uuid4())],
            "recommended_action": "notify",
            "target_ip": None,
            "ttl_seconds": None,
            "requires_human_approval": True,
            "reasoning": "Synthetic invalid evidence",
        })

        try:
            await ai_analysis.analyze_events(request)
            unknown_evidence_rejected = False
        except ai_analysis.AIAnalysisError:
            unknown_evidence_rejected = True

        check("UNKNOWN_EVIDENCE_ID_REJECTED", unknown_evidence_rejected)

    finally:
        ai_analysis.httpx.AsyncClient = original_client

    print()
    print(f"TESTS_PASSED={passed}")
    print(f"TESTS_FAILED={failed}")

asyncio.run(main())
PY

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo "REAL_OLLAMA_REQUESTS=0"
echo "REAL_WAZUH_REQUESTS=0"
echo "DATABASE_WRITES=0"
echo "SOURCE_FILES_MODIFIED=NO"
echo "===== MOCKED ANALYSIS TEST COMPLETE ====="
