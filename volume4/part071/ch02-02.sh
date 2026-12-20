# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 71 — Chapter 2: The Analysis Orchestration Agent
# Section: 2.2 Building and Testing
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
AGENT="$ROOT/app/agents/security_analysis_orchestrator.py"
TEST="$ROOT/tests/test_security_analysis_orchestrator.py"

echo "===== VM230: SECURITY ANALYSIS ORCHESTRATOR CREATION ====="

# Do not overwrite existing files.
if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: one or both target files already exist."
    exit 1
fi

cat > "$AGENT" <<'PY'
"""Read-only orchestrator for security event analysis."""

from dataclasses import dataclass

from app.agents.incident_correlation import (
    IncidentCorrelationAgent,
    IncidentCorrelationResult,
)
from app.agents.threat_analysis import ThreatAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal


@dataclass(frozen=True, slots=True)
class SecurityAnalysisResult:
    """Combined AI analysis and deterministic correlation results."""

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResult


class SecurityAnalysisOrchestrator:
    """Coordinate correlation and threat analysis without taking action."""

    def __init__(
        self,
        correlation_agent: IncidentCorrelationAgent | None = None,
        threat_agent: ThreatAnalysisAgent | None = None,
    ) -> None:
        self._correlation_agent = (
            correlation_agent or IncidentCorrelationAgent()
        )
        self._threat_agent = threat_agent or ThreatAnalysisAgent()

    async def analyze(
        self,
        request: AIAnalysisRequest,
    ) -> SecurityAnalysisResult:
        # Correlation is deterministic and runs before the AI analysis.
        correlation = self._correlation_agent.analyze(request)

        # ThreatAnalysisAgent delegates to LogAnalysisAgent internally.
        # Call it once only to avoid duplicate AI analysis.
        proposal = await self._threat_agent.analyze(request)

        return SecurityAnalysisResult(
            proposal=proposal,
            correlation=correlation,
        )
PY

cat > "$TEST" <<'PY'
"""Unit tests for SecurityAnalysisOrchestrator."""

import unittest
from unittest.mock import AsyncMock, Mock
from uuid import uuid4

from app.agents.incident_correlation import (
    IncidentCorrelationResult,
)
from app.agents.security_analysis_orchestrator import (
    SecurityAnalysisOrchestrator,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


def make_request() -> AIAnalysisRequest:
    event = SecurityEvent(
        source="wazuh",
        severity="low",
        event_category="authentication",
        event_summary="Synthetic orchestrator test event",
    )
    return AIAnalysisRequest(events=[event])


def make_proposal(request: AIAnalysisRequest) -> AIAnalysisProposal:
    return AIAnalysisProposal(
        summary="Synthetic test analysis",
        severity="low",
        confidence=0.8,
        evidence_event_ids=[request.events[0].event_id],
        recommended_action=RecommendedAction.NO_ACTION,
        reasoning="Synthetic unit-test reasoning",
    )


class TestSecurityAnalysisOrchestrator(unittest.IsolatedAsyncioTestCase):
    def setUp(self) -> None:
        self.request = make_request()
        self.proposal = make_proposal(self.request)
        self.correlation_result = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.request.events[0].event_id,),
        )

        self.correlation_agent = Mock()
        self.correlation_agent.analyze.return_value = self.correlation_result

        self.threat_agent = Mock()
        self.threat_agent.analyze = AsyncMock(return_value=self.proposal)

        self.orchestrator = SecurityAnalysisOrchestrator(
            correlation_agent=self.correlation_agent,
            threat_agent=self.threat_agent,
        )

    async def test_returns_combined_analysis_and_correlation(self):
        result = await self.orchestrator.analyze(self.request)

        self.assertIs(result.proposal, self.proposal)
        self.assertIs(result.correlation, self.correlation_result)
        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)

    async def test_propagates_threat_analysis_failure(self):
        self.threat_agent.analyze.side_effect = RuntimeError(
            "synthetic threat analysis failure"
        )

        with self.assertRaisesRegex(
            RuntimeError, "synthetic threat analysis failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)

    async def test_propagates_correlation_failure_without_ai_call(self):
        self.correlation_agent.analyze.side_effect = ValueError(
            "synthetic correlation failure"
        )

        with self.assertRaisesRegex(
            ValueError, "synthetic correlation failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_not_awaited()

    async def test_calls_threat_agent_only_once(self):
        await self.orchestrator.analyze(self.request)

        self.threat_agent.analyze.assert_awaited_once()
        self.assertEqual(self.threat_agent.analyze.await_count, 1)


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 1. Created files ---"
stat -c '%n | %U:%G | %a | %s bytes' "$AGENT" "$TEST"

echo
echo "--- 2. Run orchestrator tests ---"
cd "$ROOT"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_security_analysis_orchestrator.py' -v

echo
echo "--- 3. Run complete unit test suite ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_*.py' -v

echo
echo "SECURITY_ANALYSIS_ORCHESTRATOR_TEST_RUN_COMPLETE"
