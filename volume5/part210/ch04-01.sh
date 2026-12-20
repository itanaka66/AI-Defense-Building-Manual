# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 210 — Chapter 4: Running Through to Execution Start over Real SSH
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import json
import os
import sqlite3
import tempfile
from datetime import datetime, timezone
from uuid import uuid4
from unittest.mock import patch

from app.services import analysis_history
from app.services import execution_gateway
from app.services import firewall_authorization_signer as signer
from app.services import firewall_authorization_outbox as auth_outbox
from app.services import firewall_claim_outbox as claim_outbox
from app.services import firewall_authorization_transport as auth_transport
from app.services import firewall_claim_transport as claim_transport

TEST_KEY = "/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519"
TEST_KNOWN_HOSTS = "/etc/ai-defense-manager/credentials/firewall-executor_known_hosts"
TEST_DESTINATION = "firewall-executor-test@192.168.0.250"
EXECUTOR_ID = "claim-gate-real-ssh-test-executor"
EXECUTOR_PRINCIPAL = "claim-gate-real-ssh-test-principal"
APPROVER_PRINCIPAL = "isolated-test-approver-principal"

assert os.path.isfile(TEST_KEY)
assert os.path.isfile(TEST_KNOWN_HOSTS)

with tempfile.TemporaryDirectory(prefix="claim-gate-real-ssh-") as tmp:
    db_path = os.path.join(tmp, "isolated.db")

    with patch.object(analysis_history, "DB_PATH", db_path):
        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys=ON")

        conn.executescript("""
        CREATE TABLE action_proposals (
            proposal_id TEXT PRIMARY KEY,
            status TEXT NOT NULL,
            action_type TEXT NOT NULL,
            target_ip TEXT,
            ttl_seconds INTEGER,
            requires_human_approval INTEGER NOT NULL
        );

        CREATE TABLE action_approvals (
            proposal_id TEXT PRIMARY KEY,
            approval_id TEXT NOT NULL UNIQUE,
            decision TEXT NOT NULL
        );

        CREATE TABLE audit_logs (
            audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
            occurred_at TEXT NOT NULL,
            actor TEXT NOT NULL,
            action TEXT NOT NULL,
            target_type TEXT NOT NULL,
            target_id TEXT NOT NULL,
            reason TEXT,
            actor_principal_id TEXT
        );
        """)

        execution_gateway.initialize_execution_schema(conn)
        conn.execute("BEGIN IMMEDIATE")
        auth_outbox.initialize_schema(conn)
        claim_outbox.initialize_schema(conn)
        conn.commit()

        proposal_id = str(uuid4())
        approval_id = str(uuid4())
        now = datetime.now(timezone.utc).isoformat()

        conn.execute(
            """INSERT INTO action_proposals
               (proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval)
               VALUES (?, 'approved', 'temporary_block_ip', ?, 300, 1)""",
            (proposal_id, "8.8.8.8"),
        )
        conn.execute(
            """INSERT INTO action_approvals
               (proposal_id, approval_id, decision)
               VALUES (?, ?, 'approved')""",
            (proposal_id, approval_id),
        )
        conn.execute(
            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id,
                reason, actor_principal_id)
               VALUES (?, ?, 'action_approved', 'action_proposal', ?, ?, ?)""",
            (now, "isolated-test-approver", proposal_id,
             "isolated real SSH E2E test", APPROVER_PRINCIPAL),
        )
        conn.commit()
        conn.close()

        with (
            patch.object(auth_transport, "SSH_PRIVATE_KEY", TEST_KEY),
            patch.object(auth_transport, "SSH_KNOWN_HOSTS", TEST_KNOWN_HOSTS),
            patch.object(auth_transport, "SSH_DESTINATION", TEST_DESTINATION),
        ):
            for module_name, args in (
                ("authorization", auth_transport._ssh_arguments()),
                ("claim", claim_transport._ssh_arguments()),
            ):
                assert "-i" in args, f"{module_name}: missing identity option"
                assert args[args.index("-i") + 1] == TEST_KEY
                assert TEST_DESTINATION in args
                assert any(
                    item == f"UserKnownHostsFile={TEST_KNOWN_HOSTS}"
                    for item in args
                ), f"{module_name}: test known_hosts not enforced"

            created = signer.create_authorization_for_approved_proposal(
                proposal_id=proposal_id,
                executor_id=EXECUTOR_ID,
                executor_principal_id=EXECUTOR_PRINCIPAL,
            )
            execution_id = created["execution_id"]
            operation_id = created["operation_id"]

            auth_result = auth_transport.send_pending_authorizations(limit=1)
            assert auth_result["registered"] == 1, auth_result
            assert auth_result["failed"] == 0, auth_result
            assert auth_result["unknown"] == 0, auth_result

            claim_result = claim_transport.send_pending_claims(limit=1)
            assert claim_result["confirmed"] == 1, claim_result
            assert claim_result["unknown"] == 0, claim_result
            assert claim_result["recovery_required"] == 0, claim_result
            assert claim_result["rejected"] == 0, claim_result

            started = execution_gateway.start_execution_from_database(
                execution_id,
                EXECUTOR_ID,
                EXECUTOR_PRINCIPAL,
            )
            assert started["status"] == "executing", started

        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row

        execution = conn.execute(
            "SELECT status FROM execution_records WHERE execution_id=?",
            (execution_id,),
        ).fetchone()
        authorization = conn.execute(
            """SELECT status, response_json
               FROM firewall_authorization_outbox WHERE operation_id=?""",
            (operation_id,),
        ).fetchone()
        claim = conn.execute(
            """SELECT status, response_json, claimed_at, lease_expires_at
               FROM firewall_claim_outbox WHERE operation_id=?""",
            (operation_id,),
        ).fetchone()

        assert execution["status"] == "executing"
        assert authorization["status"] == "registered"
        assert claim["status"] == "claimed"

        auth_response = json.loads(authorization["response_json"])
        claim_response = json.loads(claim["response_json"])
        assert auth_response.get("mutated") is False
        assert claim_response.get("mutated") is False

        print("authorization_transport:", auth_result)
        print("claim_transport:", claim_result)
        print("execution_status:", execution["status"])
        print("authorization_status:", authorization["status"])
        print("claim_status:", claim["status"])
        print("authorization_mutated:", auth_response["mutated"])
        print("claim_mutated:", claim_response["mutated"])
        print("production_db_touched: false")
        print("production_ssh_account_used: false")
        print("nftables_mutated: false")
        print("firewall_mutated: false")
        print("isolated_real_ssh_e2e: SUCCESS")
        conn.close()
PY
