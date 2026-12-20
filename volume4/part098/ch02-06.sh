# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.2 The HTTP Test
# Run on: VM 230
# Script 6 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
from datetime import datetime, timedelta, timezone
from uuid import uuid4
from unittest.mock import AsyncMock, patch

os.chdir(os.environ["SHADOW"])

from fastapi.testclient import TestClient
from app.main import app
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction

token_path = pathlib.Path(
    "/var/tmp/ai-defense-manager-shadow/data/test-analyze-token.txt"
)
token = token_path.read_text().strip()
assert token, "isolated test token is empty"

event_id_1 = uuid4()
event_id_2 = uuid4()
request_id = uuid4()
now = datetime.now(timezone.utc)

proposal = AIAnalysisProposal(
    summary="シャドウ環境の統合テスト用通知提案",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id_1, event_id_2],
    recommended_action=RecommendedAction.NOTIFY,
    reasoning="同一エージェントから短時間に発生した認証イベントを確認",
)

async_analyze = AsyncMock(return_value=proposal)

payload = {
    "request_id": str(request_id),
    "requested_language": "ja",
    "events": [
        {
            "event_id": str(event_id_1),
            "source": "internal",
            "observed_at": now.isoformat(),
            "severity": "high",
            "agent_id": "shadow-test-agent",
            "agent_name": "Shadow Test Agent",
            "event_category": "authentication",
            "event_summary": "Shadow integration test event 1",
        },
        {
            "event_id": str(event_id_2),
            "source": "internal",
            "observed_at": (now + timedelta(seconds=30)).isoformat(),
            "severity": "high",
            "agent_id": "shadow-test-agent",
            "agent_name": "Shadow Test Agent",
            "event_category": "authentication",
            "event_summary": "Shadow integration test event 2",
        },
    ],
}

with (
    patch("app.agents.log_analysis.analyze_events", new=async_analyze),
    patch("app.api.analysis.save_analysis") as save_mock,
):
    client = TestClient(app)
    try:
        response = client.post(
            "/api/v1/analysis",
            json=payload,
            headers={"Authorization": f"Bearer {token}"},
        )
    finally:
        client.close()

print("HTTP_STATUS:", response.status_code)
assert response.status_code == 200, response.text

body = response.json()
report = body.get("report")
assert report is not None, "report missing from HTTP response"

print("REPORT_PRESENT: True")
print("REPORT_LANGUAGE:", report["requested_language"])
print("REPORT_SEVERITY:", report["severity"])
print("REPORT_EVENT_COUNT:", report["event_count"])
print("REPORT_EVIDENCE_COUNT:", len(report["evidence_event_ids"]))
print("REPORT_CORRELATED_COUNT:", len(report["correlated_event_ids"]))
print("REPORT_POLICY_ALLOWED:", report["policy_allowed"])
print("REPORT_ACTION_TYPE:", report["policy_action_type"])
print("REPORT_HUMAN_APPROVAL_REQUIRED:", report["requires_human_approval"])
print("REPORT_SUMMARY:", report["summary"])
print("THREAT_ANALYSIS_STUB_CALL_COUNT:", async_analyze.call_count)
print("SAVE_ANALYSIS_CALL_COUNT:", save_mock.call_count)

assert report["requested_language"] == "ja"
assert report["event_count"] == 2
assert len(report["evidence_event_ids"]) == 2
assert len(report["correlated_event_ids"]) == 2
assert report["policy_allowed"] is True
assert report["policy_action_type"] == "notify"
assert report["requires_human_approval"] is True
assert async_analyze.call_count == 1
assert save_mock.call_count == 1

print("REAL_ORCHESTRATOR_HTTP_REPORT_TEST: PASS")
print("DATABASE_PERSISTENCE_SUPPRESSED: PASS")
print("EXTERNAL_AI_AND_WAZUH_CALLS: SUPPRESSED")
PY
