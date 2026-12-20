# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 1: Building the Defense Decision into the Orchestration Agent
# Section: 1.2 Building It In
# Run on: VM 230
# Script 3 of chapter 1 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
test "$(id -u)" -eq 0

cat > "$ROOT/app/agents/security_analysis_orchestrator.py" <<'PY'
"""Coordinate security analysis, incident correlation, and defense policy."""

from dataclasses import dataclass

from app.agents.defense_policy import (
    DefensePolicyAgent,
    DefensePolicyDecision,
)
from app.agents.incident_correlation import (
    IncidentCorrelationAgent,
    IncidentCorrelationResult,
)
from app.agents.threat_analysis import ThreatAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal


@dataclass(frozen=True, slots=True)
class SecurityAnalysisResult:
    """Combined AI analysis, correlation, and server policy results."""

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResult
    policy_decision: DefensePolicyDecision


class SecurityAnalysisOrchestrator:
    """Coordinate analysis and policy evaluation without taking action."""

    def __init__(
        self,
        correlation_agent: IncidentCorrelationAgent | None = None,
        threat_agent: ThreatAnalysisAgent | None = None,
        defense_policy_agent: DefensePolicyAgent | None = None,
    ) -> None:
        self._correlation_agent = (
            correlation_agent or IncidentCorrelationAgent()
        )
        self._threat_agent = threat_agent or ThreatAnalysisAgent()
        self._defense_policy_agent = (
            defense_policy_agent or DefensePolicyAgent()
        )

    async def analyze(
        self,
        request: AIAnalysisRequest,
    ) -> SecurityAnalysisResult:
        """Analyze events, correlate incidents, and evaluate server policy."""
        correlation = self._correlation_agent.analyze(request)

        proposal = await self._threat_agent.analyze(request)

        policy_decision = self._defense_policy_agent.evaluate(
            proposal,
            request,
            correlation,
        )

        return SecurityAnalysisResult(
            proposal=proposal,
            correlation=correlation,
            policy_decision=policy_decision,
        )
PY

cat > "$ROOT/tests/test_security_analysis_orchestrator.py" <<'PY'
"""Unit tests for SecurityAnalysisOrchestrator."""

import unittest
from unittest.mock import AsyncMock, Mock

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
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
        self.policy_decision = DefensePolicyDecision(
            allowed=True,
            reason="no action required",
            action_proposal=None,
        )

        self.correlation_agent = Mock()
        self.correlation_agent.analyze.return_value = self.correlation_result

        self.threat_agent = Mock()
        self.threat_agent.analyze = AsyncMock(return_value=self.proposal)

        self.defense_policy_agent = Mock()
        self.defense_policy_agent.evaluate.return_value = self.policy_decision

        self.orchestrator = SecurityAnalysisOrchestrator(
            correlation_agent=self.correlation_agent,
            threat_agent=self.threat_agent,
            defense_policy_agent=self.defense_policy_agent,
        )

    async def test_returns_analysis_correlation_and_policy_decision(self):
        result = await self.orchestrator.analyze(self.request)

        self.assertIs(result.proposal, self.proposal)
        self.assertIs(result.correlation, self.correlation_result)
        self.assertIs(result.policy_decision, self.policy_decision)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)
        self.defense_policy_agent.evaluate.assert_called_once_with(
            self.proposal,
            self.request,
            self.correlation_result,
        )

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
        self.defense_policy_agent.evaluate.assert_not_called()

    async def test_propagates_correlation_failure_without_ai_or_policy_call(self):
        self.correlation_agent.analyze.side_effect = ValueError(
            "synthetic correlation failure"
        )

        with self.assertRaisesRegex(
            ValueError, "synthetic correlation failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_not_awaited()
        self.defense_policy_agent.evaluate.assert_not_called()

    async def test_calls_threat_agent_only_once(self):
        await self.orchestrator.analyze(self.request)

        self.threat_agent.analyze.assert_awaited_once()
        self.assertEqual(self.threat_agent.analyze.await_count, 1)

    async def test_policy_rejection_is_returned_without_action(self):
        rejected = DefensePolicyDecision(
            allowed=False,
            reason="synthetic policy rejection",
            action_proposal=None,
        )
        self.defense_policy_agent.evaluate.return_value = rejected

        result = await self.orchestrator.analyze(self.request)

        self.assertIs(result.policy_decision, rejected)
        self.assertFalse(result.policy_decision.allowed)
        self.assertIsNone(result.policy_decision.action_proposal)

    async def test_propagates_policy_evaluation_failure(self):
        self.defense_policy_agent.evaluate.side_effect = RuntimeError(
            "synthetic policy failure"
        )

        with self.assertRaisesRegex(RuntimeError, "synthetic policy failure"):
            await self.orchestrator.analyze(self.request)

        self.threat_agent.analyze.assert_awaited_once_with(self.request)
        self.defense_policy_agent.evaluate.assert_called_once_with(
            self.proposal,
            self.request,
            self.correlation_result,
        )


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$ROOT/app/agents/security_analysis_orchestrator.py"
chmod 0640 "$ROOT/app/agents/security_analysis_orchestrator.py"
chown root:root "$ROOT/tests/test_security_analysis_orchestrator.py"
chmod 0640 "$ROOT/tests/test_security_analysis_orchestrator.py"

echo "===== VM230: ORCHESTRATOR INTEGRATION TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  test_security_analysis_orchestrator \
  -v 2>/dev/null || \
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_security_analysis_orchestrator.py' -v

echo
echo "===== VM230: FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CHANGED FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/agents/security_analysis_orchestrator.py" \
  "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "ORCHESTRATOR_POLICY_INTEGRATION_COMPLETE"
