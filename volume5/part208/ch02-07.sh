# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 2: Checking with Real Signatures
# Section: 2.3 From Approval to Creating an Authorization
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && sudo -u ai-defense ./venv/bin/python - <<'PY'
import sqlite3
from contextlib import contextmanager
from unittest.mock import patch
from datetime import datetime, timedelta, timezone

from app.services import analysis_history, action_approval, firewall_authorization_signer as signer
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

conn = sqlite3.connect(":memory:")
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

@contextmanager
def isolated_connection():
    with conn:
        yield conn

now = datetime.now(timezone.utc)
ip = "8.8.8.8"
events = [
    SecurityEvent(source="wazuh", observed_at=now, severity="high",
        rule_id="isolated-test-001", source_ip=ip, agent_id="isolated-test",
        agent_name="isolated-test", event_category="authentication_attack",
        event_summary="Repeated authentication failures"),
    SecurityEvent(source="wazuh", observed_at=now + timedelta(seconds=30),
        severity="critical", rule_id="isolated-test-002", source_ip=ip,
        agent_id="isolated-test", agent_name="isolated-test",
        event_category="authentication_attack",
        event_summary="Repeated unauthorized authentication attempts"),
]
request = AIAnalysisRequest(events=events, requested_language="en")
proposal = AIAnalysisProposal(summary="Isolated authorization signing test",
    severity="critical", confidence=0.97,
    evidence_event_ids=[e.event_id for e in events],
    recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
    target_ip=ip, ttl_seconds=300, requires_human_approval=True,
    reasoning="Two correlated high-severity test events")
correlation = IncidentCorrelationAgent().analyze(request)
policy = DefensePolicyAgent().evaluate(proposal, request, correlation)
if not policy.allowed or policy.action_proposal is None:
    raise RuntimeError("Policy did not authorize isolated test proposal")

with (
    patch.object(analysis_history, "_connection", isolated_connection),
    patch.object(action_approval, "_connection", isolated_connection),
    patch.object(signer, "_connection", isolated_connection),
):
    run_id = save_analysis(request, proposal, policy,
        actor_principal_id="principal-isolated-analysis")
    row = conn.execute(
        "SELECT proposal_id FROM action_proposals WHERE run_id=?", (run_id,)
    ).fetchone()
    if row is None:
        raise RuntimeError("Test proposal missing")
    approval = decide_action(proposal_id=row["proposal_id"],
        decision="approved", actor="isolated-approver",
        actor_principal_id="principal-isolated-approver",
        reason="Isolated signing test approval")
    authorization = signer.create_authorization_for_approved_proposal(
        proposal_id=row["proposal_id"], executor_id="isolated-executor",
        executor_principal_id="principal-isolated-executor")

auth = conn.execute(
    "SELECT status, request_digest FROM firewall_authorization_outbox"
).fetchone()
claim = conn.execute(
    "SELECT status, claim_id FROM firewall_claim_outbox"
).fetchone()
print("approval:", approval["decision"])
print("authorization:", authorization["status"], authorization["operation_id"])
print("authorization_outbox:", dict(auth) if auth else None)
print("claim_outbox:", dict(claim) if claim else None)
print("production_db_touched: false")
conn.close()
PY
