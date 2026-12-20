# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 2: The Log Analysis Agent
# Section: 2.1 Building and Testing
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
cd "$ROOT"

AGENT="$ROOT/app/agents/log_analysis.py"
TEST="$ROOT/tests/test_log_analysis_agent.py"

echo "===== VM230: CREATE AND TEST LOG ANALYSIS AGENT ====="

# Do not overwrite an existing file by mistake
if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: One or both target files already exist."
    exit 1
fi

umask 027

cat > "$AGENT" <<'PY'
"""Read-only log analysis agent.

This agent delegates analysis to the existing AI analysis service.
It does not execute or authorize defensive actions.
"""

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.services.ai_analysis import analyze_events


class LogAnalysisAgent:
    """Analyze security events without performing operational actions."""

    async def analyze(
        self,
        request: AIAnalysisRequest,
    ) -> AIAnalysisProposal:
        """Return an analysis proposal from the existing analysis service."""
        return await analyze_events(request)
PY

cat > "$TEST" <<'PY'
import unittest
from unittest.mock import AsyncMock, patch

from app.agents.log_analysis import LogAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.services.ai_analysis import AIAnalysisError


class TestLogAnalysisAgent(unittest.IsolatedAsyncioTestCase):

    async def test_delegates_request_and_returns_proposal(self):
        request = AIAnalysisRequest()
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
        request = AIAnalysisRequest()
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

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 1. Syntax validation ---"
"$ROOT/venv/bin/python" -m py_compile "$AGENT" "$TEST"
echo "PY_COMPILE=PASS"

echo
echo "--- 2. Isolated unit tests ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_log_analysis_agent.py' \
    -v

echo
echo "--- 3. Created file metadata ---"
stat -c '%n | owner=%U:%G | mode=%a | size=%s' "$AGENT" "$TEST"

echo
echo "ONLY_APPROVED_FILES_CREATED=YES"
echo "EXISTING_FILES_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
