# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 2: The Analysis APIs
# Section: 2.3 Tests of /api/v1/wazuh/analyze
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow Wazuh analysis API integration tests
# Purpose: verify that Wazuh /analyze saves the authenticated principal to the history
# Changes: 1 shadow test file only. Production, existing DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow

cat > tests/test_wazuh_analysis_identity_api.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import AsyncMock, patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult


class TestWazuhAnalysisIdentityApi(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="wazuh-analysis-identity-"
        )
        self.db_path = Path(self.temp_dir.name) / "isolated.db"

        self.history_patch = patch.object(
            analysis_history, "DB_PATH", self.db_path
        )
        self.token_patch = patch.object(
            api_tokens, "DB_PATH", self.db_path
        )
        self.history_patch.start()
        self.token_patch.start()

        analysis_history.initialize_database()
        api_tokens.initialize_api_token_store()

        _, self.token = api_tokens.issue_token(
            "wazuh-analysis-identity-test",
            {"analyze"},
            1,
            principal_id="wazuh-analysis-operator",
        )
        self.client = TestClient(app)

    def tearDown(self):
        self.client.close()
        self.token_patch.stop()
        self.history_patch.stop()
        self.temp_dir.cleanup()

    def test_wazuh_analyze_persists_authenticated_principal(self):
        event_id = uuid4()
        event = SecurityEvent(
            event_id=event_id,
            source="wazuh",
            severity="low",
            event_category="test",
            event_summary="Wazuh identity propagation test",
        )
        proposal = AIAnalysisProposal(
            summary="Wazuh API identity test",
            severity="low",
            confidence=0.5,
            evidence_event_ids=[event_id],
            recommended_action="no_action",
            reasoning="Mocked analysis",
        )
        result = SimpleNamespace(
            proposal=proposal,
            correlation=IncidentCorrelationResult(
                clusters=(),
                uncorrelated_event_ids=(event_id,),
            ),
            policy_decision=DefensePolicyDecision(
                allowed=True,
                reason="No action required",
            ),
            report=None,
        )

        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator"
            ) as orchestrator,
        ):
            orchestrator.return_value.analyze = AsyncMock(
                return_value=result
            )

            response = self.client.post(
                "/api/v1/wazuh/analyze",
                headers={"Authorization": f"Bearer {self.token}"},
                json={
                    "limit": 10,
                    "since_minutes": 60,
                    "requested_language": "ja",
                },
            )

        self.assertEqual(response.status_code, 200, response.text)

        conn = sqlite3.connect(self.db_path)
        try:
            rows = conn.execute(
                "SELECT actor_principal_id FROM analysis_runs"
            ).fetchall()
        finally:
            conn.close()

        self.assertEqual(rows, [("wazuh-analysis-operator",)])


if __name__ == "__main__":
    unittest.main()
PY

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_wazuh_analysis_identity_api -v
