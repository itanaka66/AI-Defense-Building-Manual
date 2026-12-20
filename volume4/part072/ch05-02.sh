# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 5: Integration Tests over HTTP
# Section: 5.2 Adding and Running the Tests
# Run on: VM 230
# Script 2 of chapter 5 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== ADD HTTP INTEGRATION TESTS ====="
cat >> tests/test_security_analysis_api.py <<'PY'


class TestSecurityAnalysisHTTP(unittest.TestCase):
    """Exercise the registered FastAPI routes through real HTTP requests."""

    @classmethod
    def setUpClass(cls):
        from fastapi.testclient import TestClient
        from app.main import app

        # Deliberately avoid the TestClient context manager:
        # application lifespan must not initialize production databases.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.event = make_event()
        self.request_id = uuid4()
        self.event_payload = self.event.model_dump(mode="json")

    def _analysis_payload(self):
        return {
            "request_id": str(self.request_id),
            "events": [self.event_payload],
            "analysis_context": "HTTP integration test",
            "requested_language": "ja",
        }

    def _mock_orchestrator(self):
        result = make_result(self.event.event_id, self.request_id)
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(return_value=result)
        )
        return orchestrator

    def test_analysis_without_token_returns_401(self):
        response = self.client.post(
            "/api/v1/analysis",
            json=self._analysis_payload(),
        )
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_analysis_invalid_token_returns_401(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer invalid-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 401)

    def test_analysis_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer read-only-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 403)

    def test_analysis_success_returns_policy_json(self):
        orchestrator = self._mock_orchestrator()

        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.analysis.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.analysis.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer valid-analyze-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertIn("proposal", body)
        self.assertIn("correlation", body)
        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
        self.assertEqual(
            body["policy_decision"]["action_proposal"]["action_type"],
            "notify",
        )
        self.assertEqual(
            body["correlation"]["uncorrelated_event_ids"],
            [str(self.event.event_id)],
        )

    def test_wazuh_analysis_success_returns_policy_json(self):
        orchestrator = self._mock_orchestrator()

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
            patch("app.api.wazuh.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/wazuh/analyze",
                headers={"Authorization": "Bearer valid-analyze-token"},
                json={
                    "limit": 10,
                    "since_minutes": 30,
                    "requested_language": "ja",
                },
            )

        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertIn("proposal", body)
        self.assertIn("correlation", body)
        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
        self.assertEqual(
            body["policy_decision"]["action_proposal"]["action_type"],
            "notify",
        )


PY

echo "===== HTTP INTEGRATION TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api.TestSecurityAnalysisHTTP -v

echo "===== COMPLETE API TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api -v

echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_security_analysis_api.py

echo "HTTP_INTEGRATION_TESTS_COMPLETE"
