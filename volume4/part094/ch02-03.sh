# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 2: Building It
# Section: 2.3 Dedicated Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

cat > tests/test_security_report_agent.py <<'PY'
import unittest
from datetime import datetime, timezone
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import (
    IncidentCluster,
    IncidentCorrelationResult,
)
from app.agents.security_report import (
    SecurityReportAgent,
    SecurityReportError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


class TestSecurityReportAgent(unittest.TestCase):
    def setUp(self):
        self.event_id = uuid4()
        self.event = SecurityEvent(
            event_id=self.event_id,
            source="internal",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            event_category="authentication",
            event_summary="Synthetic security report test",
        )
        self.request = AIAnalysisRequest(
            events=[self.event],
            requested_language="ja",
        )
        self.proposal = AIAnalysisProposal(
            summary="Test analysis",
            severity="high",
            confidence=0.95,
            evidence_event_ids=[self.event_id],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Test reasoning",
        )
        self.correlation = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.event_id,),
        )
        self.policy = DefensePolicyDecision(
            allowed=True,
            reason="No action required",
            action_proposal=None,
        )
        self.agent = SecurityReportAgent()

    def generate(self):
        return self.agent.generate(
            self.request,
            self.proposal,
            self.correlation,
            self.policy,
        )

    def test_generates_japanese_report(self):
        report = self.generate()

        self.assertEqual(report.requested_language, "ja")
        self.assertEqual(report.severity, "high")
        self.assertEqual(report.event_count, 1)
        self.assertEqual(report.evidence_event_ids, (self.event_id,))
        self.assertEqual(report.uncorrelated_event_ids, (self.event_id,))
        self.assertEqual(report.incident_count, 0)
        self.assertTrue(report.policy_allowed)
        self.assertIsNone(report.policy_action_type)
        self.assertFalse(report.requires_human_approval)
        self.assertTrue(report.limitations)

    def test_generates_english_report(self):
        request = self.request.model_copy(
            update={"requested_language": "en"}
        )
        report = self.agent.generate(
            request, self.proposal, self.correlation, self.policy
        )

        self.assertEqual(report.requested_language, "en")
        self.assertIn("could not be correlated", report.limitations[0])

    def test_sanitizes_sensitive_text(self):
        proposal = self.proposal.model_copy(
            update={
                "summary": "Contact admin@example.com from 8.8.8.8",
                "reasoning": "Bearer abcdefghijklmnopqrstuvwxyz012345",
            }
        )
        report = self.agent.generate(
            self.request, proposal, self.correlation, self.policy
        )

        self.assertNotIn("admin@example.com", report.summary)
        self.assertNotIn("8.8.8.8", report.summary)
        self.assertNotIn("abcdefghijklmnopqrstuvwxyz012345", report.reasoning)
        self.assertIn("[REDACTED_EMAIL]", report.summary)
        self.assertIn("[REDACTED_IP]", report.summary)
        self.assertIn("[REDACTED_SECRET]", report.reasoning)

    def test_rejects_incomplete_correlation_coverage(self):
        correlation = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(),
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, self.proposal, correlation, self.policy
            )

    def test_rejects_unknown_evidence_event(self):
        proposal = self.proposal.model_copy(
            update={"evidence_event_ids": [uuid4()]}
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, proposal, self.correlation, self.policy
            )

    def test_rejects_overlap_between_correlated_and_uncorrelated(self):
        cluster = IncidentCluster(
            agent_id="agent-1",
            event_category="authentication",
            event_ids=(self.event_id,),
            started_at=self.event.observed_at,
            ended_at=self.event.observed_at,
        )
        correlation = IncidentCorrelationResult(
            clusters=(cluster,),
            uncorrelated_event_ids=(self.event_id,),
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, self.proposal, correlation, self.policy
            )

    def test_policy_rejection_is_reported_without_action(self):
        rejected = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected the proposal",
            action_proposal=None,
        )
        report = self.agent.generate(
            self.request, self.proposal, self.correlation, rejected
        )

        self.assertFalse(report.policy_allowed)
        self.assertIsNone(report.policy_action_type)
        self.assertFalse(report.requires_human_approval)
        self.assertTrue(report.limitations)

    def test_report_is_immutable(self):
        report = self.generate()

        with self.assertRaises(Exception):
            report.severity = "critical"


if __name__ == "__main__":
    unittest.main()
PY

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_report_agent
