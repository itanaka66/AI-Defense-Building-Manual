# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 1: Rechecking the Fifth Agent
# Section: 1.1 The Normal Flow and the Report Language
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import importlib
import os
import pathlib
from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, patch
from uuid import uuid4

import httpx

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

main_module = importlib.import_module("app.main")
assert pathlib.Path(main_module.__file__).resolve().is_relative_to(shadow)

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

ids = [uuid4(), uuid4()]
now = datetime.now(timezone.utc)

request = AIAnalysisRequest(
    requested_language="ja",
    events=[
        SecurityEvent(
            event_id=ids[0], source="internal",
            observed_at=now, severity="high",
            agent_id="shadow-language-check",
            event_category="authentication",
            event_summary="language field test 1",
        ),
        SecurityEvent(
            event_id=ids[1], source="internal",
            observed_at=now + timedelta(seconds=30), severity="high",
            agent_id="shadow-language-check",
            event_category="authentication",
            event_summary="language field test 2",
        ),
    ],
)

proposal = AIAnalysisProposal(
    summary="Language field check",
    severity="high",
    confidence=0.95,
    evidence_event_ids=ids,
    recommended_action=RecommendedAction.NOTIFY,
    reasoning="Integration test of the language field",
)

async def main():
    ai_stub = AsyncMock(return_value=proposal)

    with (
        patch("app.agents.log_analysis.analyze_events", new=ai_stub),
        patch("app.api.analysis.save_analysis") as save_mock,
        patch("app.core.api_auth.verify_token", return_value=True),
    ):
        transport = httpx.ASGITransport(app=main_module.app)
        async with httpx.AsyncClient(
            transport=transport, base_url="http://shadow-test"
        ) as client:
            response = await client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer shadow-test-only"},
                json=request.model_dump(mode="json"),
            )

    assert response.status_code == 200, response.text

    report = response.json()["report"]
    print("HTTP_STATUS:", response.status_code)
    print("REPORT_REQUESTED_LANGUAGE:", report.get("requested_language"))
    print("REPORT_LANGUAGE_FIELD_EXISTS:", "requested_language" in report)
    print("AI_STUB_CALL_COUNT:", ai_stub.call_count)
    print("SAVE_INTERCEPTED_CALL_COUNT:", save_mock.call_count)

    assert report["requested_language"] == "ja"
    assert ai_stub.call_count == 1
    assert save_mock.call_count == 1

    print("REPORT_LANGUAGE_FIELD_TEST: PASS")
    print("DATABASE_PERSISTENCE_SUPPRESSED: PASS")

asyncio.run(main())
PY
