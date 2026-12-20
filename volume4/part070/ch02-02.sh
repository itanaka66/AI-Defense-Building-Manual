# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 2: The Log Analysis Agent
# Section: 2.2 Fixing the Test Data
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_log_analysis_agent.py"

cat > "$TEST" <<'PY'
import unittest
from unittest.mock import AsyncMock, patch

from app.agents.log_analysis import LogAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent
from app.services.ai_analysis import AIAnalysisError


def make_request():
    event = SecurityEvent(
        source="wazuh",
        severity="low",
        event_category="authentication",
        event_summary="Synthetic unit-test event",
    )
    return AIAnalysisRequest(events=[event])


class TestLogAnalysisAgent(unittest.IsolatedAsyncioTestCase):

    async def test_delegates_request_and_returns_proposal(self):
        request = make_request()
        proposal = AIAnalysisProposal(
            recommended_action=RecommendedAction.NO_ACTION,
        )

        with patch(
            "app.agents.log_analysis.analyze_events",
            new_callable=AsyncMock,
            return_value=proposal,
        ) as mocked:
            result = await LogAnalysisAgent().analyze(request)

        mocked.assert_awaited_once_with(request)
        self.assertIs(result, proposal)

    async def test_propagates_analysis_error(self):
        request = make_request()
        expected_error = AIAnalysisError("synthetic test failure")

        with patch(
            "app.agents.log_analysis.analyze_events",
            new_callable=AsyncMock,
            side_effect=expected_error,
        ):
            with self.assertRaises(AIAnalysisError) as raised:
                await LogAnalysisAgent().analyze(request)

        self.assertIs(raised.exception, expected_error)


if __name__ == "__main__":
    unittest.main()
PY

chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: LOG ANALYSIS AGENT TEST RETRY ====="

"$ROOT/venv/bin/python" -m py_compile \
    "$ROOT/app/agents/log_analysis.py" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_log_analysis_agent.py' \
    -v

echo
echo "AGENT_SOURCE_MODIFIED=NO"
echo "TEST_FILE_UPDATED=YES"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
