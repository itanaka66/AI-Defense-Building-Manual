# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 186 — Chapter 2: The End-to-End Test
# Section: 2.1 Writing the Test
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > tests/test_analysis_approval_authorization_e2e.py <<'PY'
import base64
import json
import sqlite3
import unittest
from contextlib import contextmanager
from datetime import datetime, timedelta, timezone
from unittest.mock import patch

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCorrelationAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.services import action_approval, analysis_history
from app.services.action_approval import decide_action
from app.services.analysis_history import save_analysis
from app.services.execution_gateway import initialize_execution_schema
from app.services.firewall_authorization_outbox import initialize_schema as initialize_outbox_schema
from app.services import firewall_authorization_signer as signer


class TestAnalysisApprovalAuthorizationE2E(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript(analysis_history.SCHEMA)

        self.conn.execute(
            "ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT"
        )
        self.conn.execute(
            "ALTER TABLE audit_logs ADD COLUMN reason TEXT"
        )
        self.conn.execute(
            "ALTER TABLE audit_logs ADD COLUMN actor_principal_id TEXT"
        )

        initialize_execution_schema(self.conn)

        self.conn.execute("BEGIN IMMEDIATE")
        initialize_outbox_schema(self.conn)
        self.conn.commit()

        @contextmanager
        def isolated_connection():
            with self.conn:
                yield self.conn

        self.connection_context = isolated_connection
        self.test_private_key = Ed25519PrivateKey.generate()

    def tearDown(self):
        self.conn.close()

    def test_analysis_to_approved_signed_outbox(self):
        now = datetime.now(timezone.utc)
        target_ip = "8.8.8.8"

        events = [
            SecurityEvent(
                source="wazuh",
                observed_at=now,
                severity="high",
                rule_id="integration-test-001",
                source_ip=target_ip,
                agent_id="integration-agent",
                agent_name="integration-agent",
                event_category="authentication_attack",
                event_summary="Repeated authentication failures",
            ),
            SecurityEvent(
                source="wazuh",
                observed_at=now + timedelta(seconds=30),
                severity="critical",
                rule_id="integration-test-002",
                source_ip=target_ip,
                agent_id="integration-agent",
                agent_name="integration-agent",
                event_category="authentication_attack",
                event_summary="Repeated unauthorized authentication attempts",
            ),
        ]

        request = AIAnalysisRequest(
            events=events,
            requested_language="en",
        )

        proposal = AIAnalysisProposal(
            summary="Correlated authentication attack",
            severity="critical",
            confidence=0.97,
            evidence_event_ids=[event.event_id for event in events],
            recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
            target_ip=target_ip,
            ttl_seconds=300,
            requires_human_approval=True,
            reasoning="Two correlated high-severity security events",
        )

        correlation = IncidentCorrelationAgent().analyze(request)
        self.assertEqual(len(correlation.clusters), 1)
        self.assertEqual(len(correlation.clusters[0].event_ids), 2)

        policy_decision = DefensePolicyAgent().evaluate(
            proposal,
            request,
            correlation,
        )
        self.assertTrue(policy_decision.allowed)
        self.assertIsNotNone(policy_decision.action_proposal)

        with (
            patch.object(analysis_history, "_connection", self.connection_context),
            patch.object(action_approval, "_connection", self.connection_context),
            patch.object(signer, "_connection", self.connection_context),
            patch.object(signer, "_load_private_key", return_value=self.test_private_key),
        ):
            run_id = save_analysis(
                request,
                proposal,
                policy_decision,
                actor_principal_id="principal-analysis",
            )

            proposal_row = self.conn.execute(
                "SELECT proposal_id, status, action_type, target_ip, ttl_seconds "
                "FROM action_proposals WHERE run_id = ?",
                (run_id,),
            ).fetchone()

            self.assertIsNotNone(proposal_row)
            proposal_id = proposal_row["proposal_id"]
            self.assertEqual(proposal_row["status"], "pending")
            self.assertEqual(proposal_row["action_type"], "temporary_block_ip")
            self.assertEqual(proposal_row["target_ip"], target_ip)
            self.assertEqual(proposal_row["ttl_seconds"], 300)

            approval_result = decide_action(
                proposal_id=proposal_id,
                decision="approved",
                actor="integration-approver",
                actor_principal_id="principal-approver",
                reason="Approved by isolated integration test",
            )

            self.assertEqual(approval_result["decision"], "approved")

            authorization = signer.create_authorization_for_approved_proposal(
                proposal_id=proposal_id,
                executor_id="integration-executor",
                executor_principal_id="principal-executor",
            )

        self.assertEqual(authorization["status"], "pending")
        self.assertEqual(
            authorization["operation_id"],
            authorization["execution_id"],
        )

        execution = self.conn.execute(
            "SELECT execution_id, proposal_id, status, executor_principal_id "
            "FROM execution_records WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        self.assertIsNotNone(execution)
        self.assertEqual(execution["status"], "claimed")
        self.assertEqual(
            execution["executor_principal_id"],
            "principal-executor",
        )

        approval_audit = self.conn.execute(
            """
            SELECT audit_id, actor_principal_id
            FROM audit_logs
            WHERE action = 'action_approved'
              AND target_type = 'action_proposal'
              AND target_id = ?
            """,
            (proposal_id,),
        ).fetchone()

        self.assertIsNotNone(approval_audit)
        self.assertEqual(
            approval_audit["actor_principal_id"],
            "principal-approver",
        )
        self.assertNotEqual(
            approval_audit["actor_principal_id"],
            execution["executor_principal_id"],
        )

        outbox = self.conn.execute(
            """
            SELECT operation_id, execution_id, jti, token,
                   request_digest, status
            FROM firewall_authorization_outbox
            WHERE operation_id = ?
            """,
            (authorization["operation_id"],),
        ).fetchone()

        self.assertIsNotNone(outbox)
        self.assertEqual(outbox["status"], "pending")
        self.assertEqual(outbox["execution_id"], execution["execution_id"])
        self.assertEqual(outbox["request_digest"], authorization["request_digest"])

        envelope = json.loads(outbox["token"])
        payload = envelope["payload"]
        signature = base64.b64decode(
            envelope["signature"],
            validate=True,
        )

        self.test_private_key.public_key().verify(
            signature,
            signer.DOMAIN + signer._canonical_json(payload),
        )

        self.assertEqual(payload["operation_id"], authorization["operation_id"])
        self.assertEqual(payload["approval_id"], approval_result["approval_id"])
        self.assertEqual(payload["audit_id"], str(approval_audit["audit_id"]))
        self.assertEqual(payload["ip"], target_ip)
        self.assertEqual(payload["ttl"], 300)

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_records"
            ).fetchone()[0],
            1,
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM firewall_authorization_outbox"
            ).fetchone()[0],
            1,
        )


if __name__ == "__main__":
    unittest.main()
PY
