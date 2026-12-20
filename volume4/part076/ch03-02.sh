# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 3: Approval Tests over HTTP
# Section: 3.1 Adding Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. ADD APPROVAL HTTP TESTS ====="
cat >> tests/test_action_approval.py <<'PY'


class TestApprovalHTTP(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from fastapi.testclient import TestClient
        from app.main import app
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.proposal_id = str(uuid4())
        self.token_id = "a" * 32
        self.authorization = f"Bearer {self.token_id}.test-secret"

    def post(self, operation="approve", authorization=None):
        headers = {}
        if authorization is not None:
            headers["Authorization"] = authorization
        return self.client.post(
            f"/api/v1/approvals/{self.proposal_id}/{operation}",
            headers=headers,
        )

    def test_approval_route_requires_authentication(self):
        response = self.post()
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_approval_route_rejects_invalid_token(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.post(authorization=self.authorization)
        self.assertEqual(response.status_code, 401)

    def test_approval_route_requires_approve_scope(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.post(authorization=self.authorization)
        self.assertEqual(response.status_code, 403)

    def test_approval_route_rejects_malformed_actor_token(self):
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(
                authorization="Bearer malformed-token"
            )
        self.assertEqual(response.status_code, 401)

    def test_approve_http_success(self):
        result = {
            "proposal_id": self.proposal_id,
            "decision": "approved",
            "decided_by": self.token_id,
            "decided_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch("app.api.approvals.decide_action", return_value=result) as decide,
        ):
            response = self.post()

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "approved")
        self.assertEqual(response.json()["decided_by"], self.token_id)
        decide.assert_called_once_with(
            self.proposal_id, "approved", self.token_id
        )

    def test_reject_http_success(self):
        result = {
            "proposal_id": self.proposal_id,
            "decision": "rejected",
            "decided_by": self.token_id,
            "decided_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch("app.api.approvals.decide_action", return_value=result),
        ):
            response = self.post("reject")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "rejected")

    def test_unknown_proposal_maps_to_404(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=ProposalNotFoundError(),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 404)

    def test_already_decided_proposal_maps_to_409(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=DecisionConflictError(),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 409)

    def test_database_error_maps_to_503(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=sqlite3.OperationalError("test database failure"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 503)

    def test_integrity_error_maps_to_500(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=ApprovalIntegrityError(),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 500)
PY

echo
echo "===== 2. TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 4. APPROVAL TEST FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' tests/test_action_approval.py
sha256sum tests/test_action_approval.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

echo
echo "APPROVAL_HTTP_TESTS_COMPLETE"
