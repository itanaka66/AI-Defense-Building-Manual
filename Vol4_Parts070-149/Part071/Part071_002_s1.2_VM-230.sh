set -euo pipefail

ROOT=/opt/ai-defense-manager
AGENT="$ROOT/app/agents/incident_correlation.py"
TEST="$ROOT/tests/test_incident_correlation_agent.py"

echo "===== VM230: INCIDENT CORRELATION AGENT CREATION ====="

# Prevent accidental overwrite.
if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: one or both target files already exist."
    exit 1
fi

cat > "$AGENT" <<'PY'
"""Deterministic, read-only security event correlation agent."""

from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from uuid import UUID

from app.schemas.analysis import AIAnalysisRequest


@dataclass(frozen=True, slots=True)
class IncidentCluster:
    """A candidate cluster of related security events."""

    agent_id: str
    event_category: str
    event_ids: tuple[UUID, ...]
    started_at: datetime
    ended_at: datetime


@dataclass(frozen=True, slots=True)
class IncidentCorrelationResult:
    """Correlation output; no defensive action is performed."""

    clusters: tuple[IncidentCluster, ...]
    uncorrelated_event_ids: tuple[UUID, ...]


class IncidentCorrelationError(ValueError):
    """Raised when the input cannot be correlated safely."""


class IncidentCorrelationAgent:
    """Group events by agent and category within a fixed time window."""

    def __init__(self, window: timedelta = timedelta(minutes=10)) -> None:
        if window <= timedelta(0):
            raise ValueError("correlation window must be positive")
        self._window = window

    def analyze(self, request: AIAnalysisRequest) -> IncidentCorrelationResult:
        events = request.events
        if not events:
            raise IncidentCorrelationError("request contains no security events")

        event_ids = [event.event_id for event in events]
        if len(event_ids) != len(set(event_ids)):
            raise IncidentCorrelationError("request contains duplicate event IDs")

        grouped: dict[tuple[str, str], list[tuple[datetime, UUID]]] = {}
        uncorrelated: list[UUID] = []

        for event in events:
            if event.agent_id is None or not str(event.agent_id).strip():
                uncorrelated.append(event.event_id)
                continue

            observed_at = event.observed_at
            if observed_at.tzinfo is None or observed_at.utcoffset() is None:
                raise IncidentCorrelationError(
                    "event timestamp must be timezone-aware"
                )

            key = (str(event.agent_id), str(event.event_category))
            grouped.setdefault(key, []).append(
                (observed_at.astimezone(timezone.utc), event.event_id)
            )

        clusters: list[IncidentCluster] = []

        for (agent_id, category), items in grouped.items():
            items.sort(key=lambda item: (item[0], str(item[1])))
            index = 0

            while index < len(items):
                start_time = items[index][0]
                end_limit = start_time + self._window
                bucket: list[tuple[datetime, UUID]] = []

                while index < len(items) and items[index][0] <= end_limit:
                    bucket.append(items[index])
                    index += 1

                if len(bucket) >= 2:
                    clusters.append(
                        IncidentCluster(
                            agent_id=agent_id,
                            event_category=category,
                            event_ids=tuple(item[1] for item in bucket),
                            started_at=bucket[0][0],
                            ended_at=bucket[-1][0],
                        )
                    )
                else:
                    uncorrelated.extend(item[1] for item in bucket)

        clusters.sort(
            key=lambda cluster: (
                cluster.started_at,
                cluster.agent_id,
                cluster.event_category,
                tuple(str(event_id) for event_id in cluster.event_ids),
            )
        )
        uncorrelated.sort(key=str)

        return IncidentCorrelationResult(
            clusters=tuple(clusters),
            uncorrelated_event_ids=tuple(uncorrelated),
        )
PY

cat > "$TEST" <<'PY'
"""Unit tests for deterministic incident correlation."""

import unittest
from datetime import datetime, timedelta, timezone
from uuid import uuid4

from app.agents.incident_correlation import (
    IncidentCorrelationAgent,
    IncidentCorrelationError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.events import SecurityEvent


def make_event(
    *,
    minutes: int,
    agent_id: str | None = "agent-1",
    category: str = "authentication",
    observed_at: datetime | None = None,
) -> SecurityEvent:
    timestamp = observed_at or (
        datetime(2026, 11, 24, 12, 0, tzinfo=timezone.utc)
        + timedelta(minutes=minutes)
    )
    return SecurityEvent(
        event_id=uuid4(),
        source="wazuh",
        observed_at=timestamp,
        severity="low",
        agent_id=agent_id,
        event_category=category,
        event_summary="Synthetic correlation test event",
    )


def make_request(events: list[SecurityEvent]) -> AIAnalysisRequest:
    return AIAnalysisRequest(events=events)


class TestIncidentCorrelationAgent(unittest.TestCase):
    def setUp(self) -> None:
        self.agent = IncidentCorrelationAgent()

    def test_correlates_same_agent_and_category_within_ten_minutes(self):
        first = make_event(minutes=0)
        second = make_event(minutes=10)

        result = self.agent.analyze(make_request([first, second]))

        self.assertEqual(len(result.clusters), 1)
        cluster = result.clusters[0]
        self.assertEqual(cluster.agent_id, "agent-1")
        self.assertEqual(cluster.event_category, "authentication")
        self.assertEqual(set(cluster.event_ids), {first.event_id, second.event_id})
        self.assertEqual(len(result.uncorrelated_event_ids), 0)

    def test_does_not_chain_events_beyond_ten_minute_anchor_window(self):
        first = make_event(minutes=0)
        second = make_event(minutes=9)
        third = make_event(minutes=18)

        result = self.agent.analyze(make_request([first, second, third]))

        self.assertEqual(len(result.clusters), 1)
        self.assertEqual(
            set(result.clusters[0].event_ids),
            {first.event_id, second.event_id},
        )
        self.assertEqual(result.uncorrelated_event_ids, (third.event_id,))

    def test_does_not_correlate_different_agents_or_categories(self):
        events = [
            make_event(minutes=0, agent_id="agent-1", category="authentication"),
            make_event(minutes=1, agent_id="agent-2", category="authentication"),
            make_event(minutes=2, agent_id="agent-1", category="database"),
        ]

        result = self.agent.analyze(make_request(events))

        self.assertEqual(len(result.clusters), 0)
        self.assertEqual(
            set(result.uncorrelated_event_ids),
            {event.event_id for event in events},
        )

    def test_events_without_agent_id_remain_uncorrelated(self):
        first = make_event(minutes=0, agent_id=None)
        second = make_event(minutes=1, agent_id=None)

        result = self.agent.analyze(make_request([first, second]))

        self.assertEqual(len(result.clusters), 0)
        self.assertEqual(
            set(result.uncorrelated_event_ids),
            {first.event_id, second.event_id},
        )

    def test_normalizes_timezone_before_comparison(self):
        first = make_event(
            minutes=0,
            observed_at=datetime(2026, 11, 24, 12, 0, tzinfo=timezone.utc),
        )
        second = make_event(
            minutes=1,
            observed_at=datetime(
                2026, 11, 24, 21, 1,
                tzinfo=timezone(timedelta(hours=9)),
            ),
        )

        result = self.agent.analyze(make_request([first, second]))

        self.assertEqual(len(result.clusters), 1)
        self.assertEqual(
            result.clusters[0].ended_at - result.clusters[0].started_at,
            timedelta(minutes=1),
        )

    def test_rejects_duplicate_event_ids(self):
        event = make_event(minutes=0)
        duplicate = event.model_copy()

        with self.assertRaisesRegex(
            IncidentCorrelationError, "duplicate event IDs"
        ):
            self.agent.analyze(make_request([event, duplicate]))

    def test_rejects_non_positive_window(self):
        with self.assertRaises(ValueError):
            IncidentCorrelationAgent(window=timedelta(0))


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
echo "--- 2. Run incident correlation tests ---"
cd "$ROOT"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_incident_correlation_agent.py' -v

echo
echo "--- 3. Run complete unit test suite ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_*.py' -v

echo
echo "INCIDENT_CORRELATION_TEST_RUN_COMPLETE"
