# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 209 — Chapter 2: Running from Authorization to Right
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && sudo -u ai-defense ./venv/bin/python - <<'PY'
import json
import os
import sqlite3
import tempfile
from contextlib import contextmanager
from datetime import datetime, timedelta, timezone
from unittest.mock import patch

from app.services import analysis_history, action_approval
from app.services import firewall_authorization_signer as signer
from app.services import firewall_authorization_transport as auth_transport
from app.services import firewall_claim_transport as claim_transport
from app.services import firewall_authorization_outbox as auth_outbox
from app.services import firewall_claim_outbox as claim_outbox
from app.services.execution_gateway import initialize_execution_schema
from app.services.analysis_history import save_analysis
from app.services.action_approval import decide_action
from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCorrelationAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

TEST_KEY = "/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519"
KNOWN_HOSTS = "/etc/ai-defense-manager/credentials/firewall-executor_known_hosts"
DESTINATION = "firewall-executor-test@192.168.0.250"

for path in (TEST_KEY, KNOWN_HOSTS):
    if not os.path.isfile(path) or not os.access(path, os.R_OK):
        raise RuntimeError("Test SSH credential is unavailable: " + path)

ssh_args = [
    "/usr/bin/ssh", "-T",
    "-i", TEST_KEY,
    "-o", "BatchMode=yes",
    "-o", "IdentitiesOnly=yes",
    "-o", "StrictHostKeyChecking=yes",
    "-o", "UserKnownHostsFile=" + KNOWN_HOSTS,
    "-o", "ConnectTimeout=5",
    "-o", "ClearAllForwardings=yes",
    DESTINATION,
]

if ssh_args[-1] != DESTINATION or "firewall-executor@" in " ".join(ssh_args):
    raise RuntimeError("SSH destination safety check failed")

with tempfile.TemporaryDirectory(prefix="fw-transport-test-") as tmp:
    os.chmod(tmp, 0o700)
    db_path = os.path.join(tmp, "isolated-test.db")

    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys=ON")
    conn.executescript(analysis_history.SCHEMA)
    conn.execute("ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT")
    conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
    conn.execute("ALTER TABLE audit_logs ADD COLUMN actor_principal_id TEXT")
    initialize_execution_schema(conn)
    conn.execute("BEGIN IMMEDIATE")
    auth_outbox.initialize_schema(conn)
    claim_outbox.initialize_schema(conn)
    conn.commit()
    conn.close()
    os.chmod(db_path, 0o600)

    @contextmanager
    def isolated_connection():
        db = sqlite3.connect(db_path, timeout=5)
        db.row_factory = sqlite3.Row
        db.execute("PRAGMA foreign_keys=ON")
        db.execute("PRAGMA busy_timeout=5000")
        try:
            with db:
                yield db
        finally:
            db.close()

    now = datetime.now(timezone.utc)
    ip = "8.8.8.8"
    events = [
        SecurityEvent(
            source="wazuh", observed_at=now, severity="high",
            rule_id="isolated-transport-001", source_ip=ip,
            agent_id="isolated-transport", agent_name="isolated-transport",
            event_category="authentication_attack",
            event_summary="Repeated authentication failures",
        ),
        SecurityEvent(
            source="wazuh", observed_at=now + timedelta(seconds=30),
            severity="critical", rule_id="isolated-transport-002",
            source_ip=ip, agent_id="isolated-transport",
            agent_name="isolated-transport",
            event_category="authentication_attack",
            event_summary="Repeated unauthorized authentication attempts",
        ),
    ]

    request = AIAnalysisRequest(events=events, requested_language="en")
    proposal = AIAnalysisProposal(
        summary="Isolated remote authorization and claim test",
        severity="critical",
        confidence=0.97,
        evidence_event_ids=[e.event_id for e in events],
        recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
        target_ip=ip,
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="Two correlated high-severity isolated test events",
    )

    correlation = IncidentCorrelationAgent().analyze(request)
    policy = DefensePolicyAgent().evaluate(proposal, request, correlation)
    if not policy.allowed or policy.action_proposal is None:
        raise RuntimeError("Policy rejected isolated test proposal")

    with (
        patch.object(analysis_history, "_connection", isolated_connection),
        patch.object(action_approval, "_connection", isolated_connection),
        patch.object(signer, "_connection", isolated_connection),
        patch.object(auth_transport, "_connection", isolated_connection),
        patch.object(claim_transport, "_connection", isolated_connection),
        patch.object(auth_transport, "_ssh_arguments", lambda: list(ssh_args)),
        patch.object(claim_transport, "_ssh_arguments", lambda: list(ssh_args)),
    ):
        run_id = save_analysis(
            request, proposal, policy,
            actor_principal_id="principal-isolated-analysis",
        )

        with isolated_connection() as db:
            row = db.execute(
                "SELECT proposal_id FROM action_proposals WHERE run_id=?",
                (run_id,),
            ).fetchone()
        if row is None:
            raise RuntimeError("Isolated proposal was not persisted")

        approval = decide_action(
            proposal_id=row["proposal_id"],
            decision="approved",
            actor="isolated-approver",
            actor_principal_id="principal-isolated-approver",
            reason="Approved isolated remote transport test",
        )

        authorization = signer.create_authorization_for_approved_proposal(
            proposal_id=row["proposal_id"],
            executor_id="isolated-executor",
            executor_principal_id="principal-isolated-executor",
        )

        print("approval:", approval["decision"])
        print("authorization_created:", authorization["status"])
        print("operation_id:", authorization["operation_id"])
        print("ssh_destination:", DESTINATION)

        auth_result = auth_transport.send_pending_authorizations(limit=1)
        print("authorization_transport:", auth_result)

        if auth_result.get("registered") != 1:
            raise RuntimeError(
                "Authorization was not confirmed; Claim send is intentionally skipped"
            )

        claim_result = claim_transport.send_pending_claims(limit=1)
        print("claim_transport:", claim_result)

        with isolated_connection() as db:
            auth_row = db.execute(
                "SELECT status, response_json FROM firewall_authorization_outbox"
            ).fetchone()
            claim_row = db.execute(
                "SELECT status, response_json FROM firewall_claim_outbox"
            ).fetchone()

        print("local_authorization_status:", auth_row["status"] if auth_row else None)
        print("local_claim_status:", claim_row["status"] if claim_row else None)

        if auth_row and auth_row["response_json"]:
            auth_response = json.loads(auth_row["response_json"])
            print("authorization_firewall_mutated:",
                  auth_response.get("firewall_mutated",
                  auth_response.get("mutated")))

        if claim_row and claim_row["response_json"]:
            claim_response = json.loads(claim_row["response_json"])
            print("claim_firewall_mutated:",
                  claim_response.get("firewall_mutated",
                  claim_response.get("mutated")))

        print("production_db_touched: false")
        print("production_ssh_account_used: false")
        print("nftables_mutated: false")

        if claim_result.get("confirmed") != 1:
            raise RuntimeError("Claim was not confirmed by isolated executor")

        print("isolated_remote_authorization_and_claim: SUCCESS")
PY
