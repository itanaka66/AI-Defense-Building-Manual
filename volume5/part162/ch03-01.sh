# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 3: API Tests
# Section: 3.1 Writing the Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_authorizations_api.py <<'PY'
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import api_tokens
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
    ProposalNotApprovedError,
)
from app.services.firewall_authorization_signer import (
    FirewallAuthorizationSigningError,
)


class TestFirewallAuthorizationsAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="firewall-authorization-api-"
        )
        cls.db_path = Path(cls.temp_dir.name) / "isolated.db"

        cls.token_patch = patch.object(api_tokens, "DB_PATH", cls.db_path)
        cls.token_patch.start()
        api_tokens.initialize_api_token_store()

        cls.execute_token_id, cls.execute_token = api_tokens.issue_token(
            "isolated-firewall-execute",
            {"execute"},
            1,
            principal_id="firewall-executor-principal",
        )
        cls.read_token_id, cls.read_token = api_tokens.issue_token(
            "isolated-firewall-read",
            {"read"},
            1,
            principal_id="read-only-principal",
        )
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()
        cls.token_patch.stop()
        cls.temp_dir.cleanup()

    def setUp(self):
        self.proposal_id = str(uuid4())
        self.url = f"/api/v1/firewall-authorizations/{self.proposal_id}"

    def post(self, token=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"
        return self.client.post(self.url, headers=headers)

    def test_missing_token_returns_401(self):
        response = self.post()
        self.assertEqual(response.status_code, 401)

    def test_insufficient_scope_returns_403(self):
        response = self.post(self.read_token)
        self.assertEqual(response.status_code, 403)

    def test_success_returns_metadata_without_token(self):
        result = {
            "operation_id": str(uuid4()),
            "execution_id": str(uuid4()),
            "status": "pending",
            "request_digest": "a" * 64,
            "token_expires_at": 1900000000,
        }

        with patch(
            "app.api.firewall_authorizations.create_authorization_for_approved_proposal",
            return_value=result,
        ) as signer:
            response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), result)
        self.assertNotIn("token", response.json())
        self.assertNotIn(self.execute_token, response.text)
        signer.assert_called_once_with(
            proposal_id=self.proposal_id,
            executor_id=self.execute_token_id,
            executor_principal_id="firewall-executor-principal",
        )

    def test_invalid_proposal_uuid_returns_422(self):
        response = self.client.post(
            "/api/v1/firewall-authorizations/not-a-uuid",
            headers={"Authorization": f"Bearer {self.execute_token}"},
        )
        self.assertEqual(response.status_code, 422)

    def test_unapproved_proposal_returns_409(self):
        with patch(
            "app.api.firewall_authorizations.create_authorization_for_approved_proposal",
            side_effect=ProposalNotApprovedError("not approved"),
        ):
            response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 409)

    def test_execution_conflict_returns_409(self):
        with patch(
            "app.api.firewall_authorizations.create_authorization_for_approved_proposal",
            side_effect=ExecutionConflictError("conflict"),
        ):
            response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 409)

    def test_integrity_error_returns_500(self):
        with patch(
            "app.api.firewall_authorizations.create_authorization_for_approved_proposal",
            side_effect=ExecutionIntegrityError("integrity failure"),
        ):
            response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 500)

    def test_signing_service_error_returns_503(self):
        with patch(
            "app.api.firewall_authorizations.create_authorization_for_approved_proposal",
            side_effect=FirewallAuthorizationSigningError("signing failure"),
        ):
            response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 503)


if __name__ == "__main__":
    unittest.main()
PY
