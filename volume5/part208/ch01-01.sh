# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 1: Test from Authorization to Execution Start
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && test ! -e tests/test_firewall_claim_gate_e2e.py && cat > tests/test_firewall_claim_gate_e2e.py <<'PY'
import base64
import hashlib
import json
import sqlite3
import tempfile
import time
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from app.services import analysis_history
from app.services import firewall_authorization_transport as auth_transport
from app.services import firewall_claim_transport as claim_transport
from app.services.execution_gateway import (
    initialize_execution_schema,
    claim_execution_from_database,
    start_execution_from_database,
)
from app.services.firewall_authorization_outbox import (
    enqueue_authorization,
    initialize_schema as initialize_authorization_schema,
)
from app.services.firewall_claim_outbox import (
    initialize_schema as initialize_claim_schema,
)


class TestFirewallClaimGateE2E(unittest.TestCase):
    def test_authorization_claim_and_execution_start_end_to_end(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "claim-gate-e2e.db"
            proposal_id = str(uuid4())

            conn = sqlite3.connect(db_path)
            conn.row_factory = sqlite3.Row
            conn.execute("PRAGMA foreign_keys = ON")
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
            initialize_execution_schema(conn)
            conn.execute(
                """INSERT INTO action_proposals
                   VALUES (?, 'approved', 'temporary_block_ip',
                           '8.8.8.8', 300, 1)""",
                (proposal_id,),
            )
            conn.execute(
                "INSERT INTO action_approvals VALUES (?, 'approved')",
                (proposal_id,),
            )
            conn.commit()
            conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                execution = claim_execution_from_database(
                    proposal_id, "claim-gate-e2e-executor"
                )
                execution_id = execution["execution_id"]
                self.assertEqual(execution["status"], "claimed")

                now = int(time.time())
                payload = {
                    "operation_id": execution_id,
                    "jti": uuid4().hex,
                    "token_expires_at": now + 3600,
                    "block_expires_at": now + 600,
                }
                canonical = json.dumps(
                    payload,
                    sort_keys=True,
                    separators=(",", ":"),
                    ensure_ascii=False,
                    allow_nan=False,
                ).encode("utf-8")
                digest = hashlib.sha256(canonical).hexdigest()
                token = json.dumps(
                    {
                        "payload": payload,
                        "signature": base64.b64encode(b"x" * 64).decode("ascii"),
                    },
                    sort_keys=True,
                    separators=(",", ":"),
                    ensure_ascii=False,
                )

                conn = sqlite3.connect(db_path)
                conn.row_factory = sqlite3.Row
                conn.execute("PRAGMA foreign_keys = ON")
                conn.execute("BEGIN IMMEDIATE")
                initialize_authorization_schema(conn)
                initialize_claim_schema(conn)
                enqueue_authorization(
                    conn,
                    operation_id=execution_id,
                    execution_id=execution_id,
                    jti=payload["jti"],
                    token=token,
                    request_digest=digest,
                    created_at="2026-12-17T00:00:00+00:00",
                )
                conn.commit()
                conn.close()

                authorization_response = json.dumps({
                    "ok": True,
                    "action": "authorize",
                    "operation_id": execution_id,
                    "status": "authorized",
                    "expires_at": payload["block_expires_at"],
                    "request_digest": digest,
                    "mutated": False,
                })
                with patch.object(
                    auth_transport, "_send_record",
                    return_value=authorization_response,
                ):
                    auth_result = auth_transport.send_pending_authorizations()

                self.assertEqual(auth_result["registered"], 1)
                self.assertEqual(auth_result["failed"], 0)

                def confirmed_claim(record):
                    claimed_at = int(time.time())
                    return json.dumps({
                        "ok": True,
                        "action": "claim",
                        "operation_id": record["operation_id"],
                        "claim_id": record["claim_id"],
                        "request_digest": record["request_digest"],
                        "claimed_at": claimed_at,
                        "lease_expires_at": claimed_at + 30,
                        "claim_persisted": True,
                        "firewall_mutated": False,
                    })

                with patch.object(
                    claim_transport, "_send_claim_record",
                    side_effect=confirmed_claim,
                ):
                    claim_result = claim_transport.send_pending_claims()

                self.assertEqual(claim_result["confirmed"], 1)
                self.assertEqual(claim_result["unknown"], 0)
                self.assertEqual(claim_result["recovery_required"], 0)

                started = start_execution_from_database(
                    execution_id, "claim-gate-e2e-executor"
                )
                self.assertEqual(started["status"], "executing")

                conn = sqlite3.connect(db_path)
                conn.row_factory = sqlite3.Row
                auth = conn.execute(
                    "SELECT status FROM firewall_authorization_outbox "
                    "WHERE operation_id = ?",
                    (execution_id,),
                ).fetchone()
                claim = conn.execute(
                    "SELECT status, response_json FROM firewall_claim_outbox "
                    "WHERE operation_id = ?",
                    (execution_id,),
                ).fetchone()
                execution_status = conn.execute(
                    "SELECT status FROM execution_records WHERE execution_id = ?",
                    (execution_id,),
                ).fetchone()
                conn.close()

                self.assertEqual(auth["status"], "registered")
                self.assertEqual(claim["status"], "claimed")
                self.assertIs(
                    json.loads(claim["response_json"])["firewall_mutated"],
                    False,
                )
                self.assertEqual(execution_status["status"], "executing")


if __name__ == "__main__":
    unittest.main()
PY
