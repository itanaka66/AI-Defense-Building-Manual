# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 1: Tests for the Edges of the Wazuh API
# Section: 1.2 Adding Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

ROOT=/opt/ai-defense-manager

cat > "$ROOT/tests/test_wazuh_api_edges.py" <<'PY'
import sqlite3
import unittest
from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import AsyncMock, patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_analysis_orchestrator import SecurityAnalysisResult
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.services.wazuh_relay import WazuhRelayError
from app.main import app


class TestWazuhAPIEdgeCases(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Do not enter the TestClient context manager:
        # production lifespan and database initialization must not run.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.event = SecurityEvent(
            event_id=uuid4(),
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="5710",
            agent_id="001",
            agent_name="worker-01",
            event_category="authentication",
            event_summary="SSH authentication failure",
        )
        self.headers = {"Authorization": "Bearer test-token"}

    def _analysis_result(self):
        proposal = AIAnalysisProposal(
            summary="Test analysis",
            severity="high",
            confidence=0.95,
            evidence_event_ids=[self.event.event_id],
            recommended_action=RecommendedAction.NOTIFY,
            reasoning="Test reasoning",
        )
        action = ActionProposal(
            source_analysis_id=uuid4(),
            action_type=ActionType.NOTIFY,
            evidence_event_ids=[self.event.event_id],
            requires_human_approval=True,
        )
        return SecurityAnalysisResult(
            proposal=proposal,
            correlation=IncidentCorrelationResult(
                clusters=(),
                uncorrelated_event_ids=(self.event.event_id,),
            ),
            policy_decision=SimpleNamespace(
                allowed=True,
                reason="Policy permits notification",
                action_proposal=action,
            ),
        )

    def _post_analyze(self):
        return self.client.post(
            "/api/v1/wazuh/analyze",
            headers=self.headers,
            json={
                "limit": 10,
                "since_minutes": 30,
                "requested_language": "ja",
            },
        )

    def test_get_events_success(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ) as fetch,
        ):
            response = self.client.get(
                "/api/v1/wazuh/events?limit=10&since_minutes=30",
                headers=self.headers,
            )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()), 1)
        self.assertEqual(response.json()[0]["agent_name"], "worker-01")
        fetch.assert_awaited_once_with(limit=10, since_minutes=30)

    def test_get_events_without_token_returns_401(self):
        response = self.client.get("/api/v1/wazuh/events")
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_get_events_invalid_token_returns_401(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 401)

    def test_get_events_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 403)

    def test_get_events_relay_error_returns_502(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(
                    side_effect=WazuhRelayError("relay unavailable")
                ),
            ),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 502)

    def test_post_analyze_without_token_returns_401(self):
        response = self.client.post(
            "/api/v1/wazuh/analyze",
            json={"limit": 10, "since_minutes": 30},
        )
        self.assertEqual(response.status_code, 401)

    def test_post_analyze_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 403)

    def test_post_analyze_no_events_returns_404(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[]),
            ),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 404)

    def test_post_analyze_relay_error_returns_502(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(
                    side_effect=WazuhRelayError("relay unavailable")
                ),
            ),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 502)

    def test_post_analyze_history_failure_returns_503(self):
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(return_value=self._analysis_result())
        )
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch(
                "app.api.wazuh.asyncio.to_thread",
                new=AsyncMock(
                    side_effect=sqlite3.OperationalError("test failure")
                ),
            ),
        ):
            response = self._post_analyze()

        self.assertEqual(response.status_code, 503)
        self.assertEqual(
            response.json()["detail"],
            "Analysis succeeded but history could not be saved",
        )


if __name__ == "__main__":
    unittest.main()
PY

echo "===== 1. TARGETED WAZUH API EDGE TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_wazuh_api_edges.py' -v
TARGET_RC=$?
echo "TARGETED_TEST_EXIT=$TARGET_RC"

if [ "$TARGET_RC" -eq 0 ]; then
    echo
    echo "===== 2. FULL TEST SUITE ====="
    PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
      -s "$ROOT/tests" -p 'test_*.py' -v
    FULL_RC=$?
    echo "FULL_TEST_EXIT=$FULL_RC"
else
    echo "FULL_TEST_SKIPPED=targeted tests failed"
fi

echo
echo "===== 3. NEW TEST FILE METADATA ====="
stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s' \
  "$ROOT/tests/test_wazuh_api_edges.py"
sha256sum "$ROOT/tests/test_wazuh_api_edges.py"
