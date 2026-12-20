# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 71 — Chapter 3: The Defense Decision Agent
# Section: 3.3 Building and Testing It
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
test "$(id -u)" -eq 0
test -d "$ROOT/app/agents"
test -d "$ROOT/tests"
getent group ai-defense >/dev/null

cat > "$ROOT/app/agents/defense_policy.py" <<'PY'
from dataclasses import dataclass

from app.agents.incident_correlation import IncidentCorrelationResult
from app.schemas.action import ActionProposal, ActionType, ApprovalStatus
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction


@dataclass(frozen=True, slots=True)
class DefensePolicyDecision:
    allowed: bool
    reason: str
    action_proposal: ActionProposal | None = None


class DefensePolicyAgent:
    """Apply deterministic server-side policy; never execute defensive actions."""

    BLOCK_MIN_CONFIDENCE = 0.90
    BLOCK_SEVERITIES = frozenset({"high", "critical"})

    def evaluate(
        self,
        proposal: AIAnalysisProposal,
        request: AIAnalysisRequest,
        correlation: IncidentCorrelationResult,
    ) -> DefensePolicyDecision:
        request_ids = [event.event_id for event in request.events]
        if not request_ids or len(request_ids) != len(set(request_ids)):
            return DefensePolicyDecision(False, "request events are empty or contain duplicate IDs")

        cluster_ids = [
            event_id
            for cluster in correlation.clusters
            for event_id in cluster.event_ids
        ]
        uncorrelated_ids = list(correlation.uncorrelated_event_ids)
        correlation_ids = cluster_ids + uncorrelated_ids

        if len(correlation_ids) != len(set(correlation_ids)):
            return DefensePolicyDecision(False, "correlation result contains duplicate event IDs")
        if not set(correlation_ids).issubset(set(request_ids)):
            return DefensePolicyDecision(False, "correlation result contains unknown event IDs")

        evidence_ids = proposal.evidence_event_ids
        if not evidence_ids or len(evidence_ids) != len(set(evidence_ids)):
            return DefensePolicyDecision(False, "evidence IDs are empty or contain duplicates")
        if not set(evidence_ids).issubset(set(request_ids)):
            return DefensePolicyDecision(False, "proposal references unknown evidence events")
        if not set(evidence_ids).issubset(set(correlation_ids)):
            return DefensePolicyDecision(False, "proposal evidence is absent from correlation result")

        action = proposal.recommended_action
        if action == RecommendedAction.NO_ACTION:
            return DefensePolicyDecision(True, "no action required")

        action_mapping = {
            RecommendedAction.NOTIFY: ActionType.NOTIFY,
            RecommendedAction.COLLECT_EVIDENCE: ActionType.COLLECT_EVIDENCE,
            RecommendedAction.TEMPORARY_BLOCK_IP: ActionType.TEMPORARY_BLOCK_IP,
        }
        action_type = action_mapping.get(action)
        if action_type is None:
            return DefensePolicyDecision(False, f"unsupported action type: {action.value}")

        if action == RecommendedAction.TEMPORARY_BLOCK_IP:
            if proposal.severity not in self.BLOCK_SEVERITIES:
                return DefensePolicyDecision(False, "IP blocking requires high or critical severity")
            if proposal.confidence < self.BLOCK_MIN_CONFIDENCE:
                return DefensePolicyDecision(False, "IP blocking requires confidence of at least 0.90")

            evidence_set = set(evidence_ids)
            matching_cluster = any(
                len(evidence_set.intersection(cluster.event_ids)) >= 2
                and evidence_set.issubset(set(cluster.event_ids))
                for cluster in correlation.clusters
            )
            if not matching_cluster:
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence must belong to one correlated incident",
                )

        try:
            action_proposal = ActionProposal(
                source_analysis_id=request.request_id,
                action_type=action_type,
                target_ip=proposal.target_ip,
                ttl_seconds=proposal.ttl_seconds,
                evidence_event_ids=evidence_ids,
                approval_status=ApprovalStatus.PENDING,
                requires_human_approval=True,
            )
        except (TypeError, ValueError) as exc:
            return DefensePolicyDecision(
                False,
                f"action proposal violates server constraints: {exc}",
            )

        return DefensePolicyDecision(
            True,
            "action proposal passed server policy",
            action_proposal,
        )
PY

cat > "$ROOT/tests/test_defense_policy_agent.py" <<'PY'
import unittest
from datetime import datetime, timezone
from uuid import uuid4

from pydantic import ValidationError

from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCluster, IncidentCorrelationResult
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent


class TestDefensePolicyAgent(unittest.TestCase):
    def setUp(self):
        self.agent = DefensePolicyAgent()
        self.events = [
            SecurityEvent(
                event_id=uuid4(),
                source="wazuh",
                observed_at=datetime(2026, 11, 24, 5, 0, tzinfo=timezone.utc),
                severity="high",
                agent_id="agent-1",
                event_category="authentication",
                event_summary=f"Failed login {i}",
            )
            for i in range(2)
        ]
        self.request = AIAnalysisRequest(events=self.events)
        self.ids = [event.event_id for event in self.events]
        self.cluster = IncidentCluster(
            agent_id="agent-1",
            event_category="authentication",
            event_ids=tuple(self.ids),
            started_at=self.events[0].observed_at,
            ended_at=self.events[1].observed_at,
        )
        self.correlation = IncidentCorrelationResult(
            clusters=(self.cluster,),
            uncorrelated_event_ids=(),
        )

    def proposal(self, action=RecommendedAction.NOTIFY, **overrides):
        values = {
            "summary": "Suspicious activity detected",
            "severity": "high",
            "confidence": 0.95,
            "evidence_event_ids": self.ids,
            "recommended_action": action,
            "reasoning": "Two related events were observed.",
        }
        values.update(overrides)
        return AIAnalysisProposal(**values)

    def test_notify_forces_human_approval_even_if_ai_says_false(self):
        result = self.agent.evaluate(
            self.proposal(requires_human_approval=False),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed)
        self.assertTrue(result.action_proposal.requires_human_approval)
        self.assertEqual(result.action_proposal.approval_status.value, "pending")

    def test_collect_evidence_is_supported(self):
        result = self.agent.evaluate(
            self.proposal(RecommendedAction.COLLECT_EVIDENCE),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed)
        self.assertEqual(result.action_proposal.action_type.value, "collect_evidence")

    def test_no_action_does_not_create_action(self):
        result = self.agent.evaluate(
            self.proposal(RecommendedAction.NO_ACTION),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed)
        self.assertIsNone(result.action_proposal)

    def test_monitor_and_human_review_are_rejected(self):
        for action in (RecommendedAction.MONITOR, RecommendedAction.HUMAN_REVIEW):
            with self.subTest(action=action):
                result = self.agent.evaluate(
                    self.proposal(action), self.request, self.correlation
                )
                self.assertFalse(result.allowed)
                self.assertIsNone(result.action_proposal)

    def test_private_ip_block_is_rejected_by_schema(self):
        with self.assertRaises(ValidationError):
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="192.168.1.10",
                ttl_seconds=300,
            )

    def test_ttl_over_900_is_rejected_by_schema(self):
        with self.assertRaises(ValidationError):
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=901,
            )

    def test_duplicate_evidence_is_rejected(self):
        result = self.agent.evaluate(
            self.proposal(evidence_event_ids=[self.ids[0], self.ids[0]]),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("duplicates", result.reason)

    def test_unknown_evidence_is_rejected(self):
        result = self.agent.evaluate(
            self.proposal(evidence_event_ids=[uuid4()]),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("unknown evidence", result.reason)

    def test_evidence_missing_from_correlation_is_rejected(self):
        incomplete = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.ids[0],),
        )
        result = self.agent.evaluate(
            self.proposal(), self.request, incomplete
        )
        self.assertFalse(result.allowed)
        self.assertIn("absent from correlation", result.reason)

    def test_block_requires_high_or_critical_severity(self):
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                severity="medium",
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("severity", result.reason)

    def test_block_requires_minimum_confidence(self):
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                confidence=0.89,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("confidence", result.reason)

    def test_block_requires_two_evidence_events_in_same_cluster(self):
        split = IncidentCorrelationResult(
            clusters=(
                IncidentCluster(
                    "agent-1",
                    "authentication",
                    (self.ids[0],),
                    self.events[0].observed_at,
                    self.events[0].observed_at,
                ),
            ),
            uncorrelated_event_ids=(self.ids[1],),
        )
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            self.request,
            split,
        )
        self.assertFalse(result.allowed)
        self.assertIn("one correlated incident", result.reason)

    def test_valid_block_is_pending_and_human_approved(self):
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
                requires_human_approval=True,
            ),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed, result.reason)
        self.assertEqual(result.action_proposal.approval_status.value, "pending")
        self.assertTrue(result.action_proposal.requires_human_approval)

    def test_unknown_correlation_event_is_rejected(self):
        invalid = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(uuid4(),),
        )
        result = self.agent.evaluate(
            self.proposal(), self.request, invalid
        )
        self.assertFalse(result.allowed)
        self.assertIn("correlation result contains unknown", result.reason)


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$ROOT/app/agents/defense_policy.py"
chmod 0640 "$ROOT/app/agents/defense_policy.py"
chown root:root "$ROOT/tests/test_defense_policy_agent.py"
chmod 0640 "$ROOT/tests/test_defense_policy_agent.py"

echo "===== VM230: DEFENSE POLICY AGENT TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_defense_policy_agent.py' -v

echo
echo "===== VM230: FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CREATED FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/agents/defense_policy.py" \
  "$ROOT/tests/test_defense_policy_agent.py"
