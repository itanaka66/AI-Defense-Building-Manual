# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.3 Building the Monitoring API
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY ROUTER REGISTRATION ====="
grep -n 'dependencies_router\|include_router' app/main.py

echo
echo "===== DEPENDENCY API AUTH TESTS ====="
./venv/bin/python - <<'PY'
import unittest
from unittest.mock import AsyncMock, patch
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)

healthy = {
    "status": "ok",
    "dependencies": {
        "database": {"status": "ok", "code": "ready", "latency_ms": 1},
        "ollama": {"status": "ok", "code": "reachable", "latency_ms": 2},
        "wazuh_relay": {"status": "ok", "code": "reachable", "latency_ms": 3},
    },
}

suite = unittest.TestSuite()

class DependencyAPITests(unittest.TestCase):
    def test_missing_token_is_rejected(self):
        response = client.get("/dependencies")
        self.assertEqual(response.status_code, 401)

    def test_read_scope_is_required(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = client.get(
                "/dependencies",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 401)

    def test_valid_read_token_returns_status(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.dependencies.get_dependency_status",
                new=AsyncMock(return_value=healthy),
            ),
        ):
            response = client.get(
                "/dependencies",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "ok")
        self.assertNotIn("token", response.text.lower())
        self.assertNotIn("credential", response.text.lower())

    def test_no_external_details_are_exposed_on_failure(self):
        degraded = {
            "status": "degraded",
            "dependencies": {
                "database": {"status": "ok", "code": "ready", "latency_ms": 1},
                "ollama": {"status": "unavailable", "code": "timeout", "latency_ms": 3000},
                "wazuh_relay": {"status": "unavailable", "code": "connection_or_tls_error", "latency_ms": 5},
            },
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.dependencies.get_dependency_status",
                new=AsyncMock(return_value=degraded),
            ),
        ):
            response = client.get(
                "/dependencies",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertNotIn("192.168.", response.text)
        self.assertNotIn("Bearer", response.text)

suite.addTests(unittest.defaultTestLoader.loadTestsFromTestCase(DependencyAPITests))
result = unittest.TextTestRunner(verbosity=2).run(suite)
raise SystemExit(not result.wasSuccessful())
PY

echo
echo "===== EXISTING API REGRESSION TESTS ====="
./venv/bin/python -m unittest \
  tests.test_wazuh_api_edges \
  tests.test_security_analysis_api \
  tests.test_api_tokens \
  -v
