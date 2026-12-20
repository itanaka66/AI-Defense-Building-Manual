# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 3: The Threat Analysis Agent
# Section: 3.2 Building and Testing
# Run on: VM 230
# Script 3 of chapter 3 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
AGENT="$ROOT/app/agents/threat_analysis.py"
TEST="$ROOT/tests/test_threat_analysis_agent.py"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: Run as root."
    exit 1
fi

if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: One or more target files already exist. No files overwritten."
    exit 1
fi

python3 - <<'PY'
from pathlib import Path

agent = Path("/opt/ai-defense-manager/app/agents/threat_analysis.py")
test = Path("/opt/ai-defense-manager/tests/test_threat_analysis_agent.py")

agent_source = '''"""Threat analysis agent with independent evidence validation.

The agent delegates initial analysis to LogAnalysisAgent, then independently
checks that every cited evidence event belongs to the supplied request.
It does not execute or authorize defensive actions.
"""

from app.agents.log_analysis import LogAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal


class ThreatAnalysisError(ValueError):
    """Raised when an analysis proposal fails independent validation."""


class ThreatAnalysisAgent:
    """Validate threat analysis proposals against their source events."""

    def __init__(self, log_agent: LogAnalysisAgent | None = None) -> None:
        self._log_agent = log_agent or LogAnalysisAgent()

    async def analyze(self, request: AIAnalysisRequest) -> AIAnalysisProposal:
        """Analyze events and independently validate the resulting proposal."""
        proposal = await self._log_agent.analyze(request)
        return self.validate(request, proposal)

    @staticmethod
    def validate(
        request: AIAnalysisRequest,
        proposal: AIAnalysisProposal,
    ) -> AIAnalysisProposal:
        """Reject duplicate, missing, or unrelated evidence references."""
        if not request.events:
            raise ThreatAnalysisError("request contains no security events")

        input_ids = [event.event_id for event in request.events]
        if len(input_ids) != len(set(input_ids)):
            raise ThreatAnalysisError("request contains duplicate event IDs")

        evidence_ids = proposal.evidence_event_ids
        if not evidence_ids:
            raise ThreatAnalysisError("proposal contains no evidence event IDs")

        if len(evidence_ids) != len(set(evidence_ids)):
            raise ThreatAnalysisError("proposal contains duplicate evidence event IDs")

        input_id_set = set(input_ids)
        unknown_ids = set(evidence_ids) - input_id_set
        if unknown_ids:
            raise ThreatAnalysisError(
                "proposal references evidence outside the supplied request"
            )

        return proposal
'''

test_source = '''import unittest
from unittest.mock import AsyncMock

from uuid import uuid4

from app.agents.threat_analysis import (
    ThreatAnalysisAgent,
    ThreatAnalysisError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


def make_event():
    return SecurityEvent(
        source="wazuh",
        severity="medium",
        event_category="authentication",
        event_summary="Synthetic threat-analysis test event",
    )


def make_request(events=None):
    return AIAnalysisRequest(events=events or [make_event()])


def make_proposal(evidence_ids):
    return AIAnalysisProposal(
        summary="Synthetic threat-analysis proposal",
        severity="medium",
        confidence=0.7,
        evidence_event_ids=evidence_ids,
        recommended_action=RecommendedAction.HUMAN_REVIEW,
        reasoning="Synthetic unit-test reasoning",
    )


class TestThreatAnalysisAgent(unittest.IsolatedAsyncioTestCase):

    async def test_analyze_delegates_and_validates_proposal(self):
        request = make_request()
        proposal = make_proposal([request.events[0].event_id])
        log_agent = type("FakeLogAgent", (), {})()
        log_agent.analyze = AsyncMock(return_value=proposal)

        result = await ThreatAnalysisAgent(log_agent).analyze(request)

        log_agent.analyze.assert_awaited_once_with(request)
        self.assertIs(result, proposal)

    async def test_rejects_duplicate_input_event_ids(self):
        event = make_event()
        request = make_request([event, event])
        proposal = make_proposal([event.event_id])

        with self.assertRaisesRegex(ThreatAnalysisError, "duplicate event IDs"):
            ThreatAnalysisAgent.validate(request, proposal)

    async def test_rejects_duplicate_evidence_ids(self):
        request = make_request()
        event_id = request.events[0].event_id
        proposal = make_proposal([event_id, event_id])

        with self.assertRaisesRegex(
            ThreatAnalysisError, "duplicate evidence event IDs"
        ):
            ThreatAnalysisAgent.validate(request, proposal)

    async def test_rejects_evidence_not_in_request(self):
        request = make_request()
        proposal = make_proposal([uuid4()])

        with self.assertRaisesRegex(
            ThreatAnalysisError, "outside the supplied request"
        ):
            ThreatAnalysisAgent.validate(request, proposal)

    async def test_accepts_valid_evidence(self):
        request = make_request()
        proposal = make_proposal([request.events[0].event_id])

        result = ThreatAnalysisAgent.validate(request, proposal)

        self.assertIs(result, proposal)


if __name__ == "__main__":
    unittest.main()
'''

agent.write_text(agent_source, encoding="utf-8")
test.write_text(test_source, encoding="utf-8")
PY

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo "===== VM230: THREAT ANALYSIS AGENT TESTS ====="

"$ROOT/venv/bin/python" -m py_compile "$AGENT" "$TEST"

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_threat_analysis_agent.py' \
  -v

echo
echo "===== FILE STATUS ====="
stat -c '%A %U:%G %n' "$AGENT" "$TEST"

echo
echo "NEW_AGENT_FILES_CREATED=2"
echo "EXISTING_FILES_OVERWRITTEN=NO"
echo "API_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "OLLAMA_REQUEST_SENT=NO"
echo "SERVICE_RESTARTED=NO"
