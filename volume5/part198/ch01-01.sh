# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 198 — Chapter 1: From Sending to Reconciliation
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_claim_transport_integration.py <<'PY'
import json
import sqlite3
import tempfile
import unittest
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import patch

from app.services import firewall_authorization_outbox as authorization_outbox
from app.services import firewall_claim_outbox as claim_outbox
from app.services import firewall_claim_transport as transport


OPERATION_ID = "11111111-1111-4111-8111-111111111111"
EXECUTION_ID = "33333333-3333-4333-8333-333333333333"
CLAIM_ID = "22222222-2222-4222-8222-222222222222"
JTI = "c" * 64
DIGEST = "a" * 64
CLAIMED_AT = 2000000000


class TestClaimTransportSQLiteIntegration(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = Path(self.temp_dir.name) / "claim-integration.db"

        with self._connection() as conn:
            conn.execute("BEGIN IMMEDIATE")
            conn.execute(
                "CREATE TABLE execution_records "
                "(execution_id TEXT PRIMARY KEY)"
            )
            authorization_outbox.initialize_schema(conn)
            conn.execute(
                "INSERT INTO execution_records (execution_id) VALUES (?)",
                (EXECUTION_ID,),
            )
            conn.execute(
                """
                INSERT INTO firewall_authorization_outbox
                    (operation_id, execution_id, jti, token,
                     request_digest, status, created_at)
                VALUES (?, ?, ?, ?, ?, 'registered', ?)
                """,
                (
                    OPERATION_ID,
                    EXECUTION_ID,
                    JTI,
                    "test-token",
                    DIGEST,
                    "2026-12-16T00:00:00+00:00",
                ),
            )
            claim_outbox.initialize_schema(conn)
            claim_outbox.enqueue_claim(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                claim_id=CLAIM_ID,
                created_at="2026-12-16T00:00:01+00:00",
            )
            conn.commit()

    def tearDown(self):
        self.temp_dir.cleanup()

    @contextmanager
    def _connection(self):
        conn = sqlite3.connect(str(self.db_path), timeout=5.0)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute("PRAGMA busy_timeout = 5000")
        try:
            with conn:
                yield conn
        finally:
            conn.close()

    def _lookup_response(self):
        return json.dumps(
            {
                "ok": True,
                "action": "claim_lookup",
                "found": True,
                "operation_id": OPERATION_ID,
                "request_digest": DIGEST,
                "claim": {
                    "claim_id": CLAIM_ID,
                    "claimed_at": CLAIMED_AT,
                    "lease_expires_at": CLAIMED_AT + 30,
                },
                "database_mutated": False,
                "firewall_mutated": False,
            },
            sort_keys=True,
            separators=(",", ":"),
        )

    def test_send_unknown_then_reconcile_to_claimed(self):
        with patch.object(
            transport, "_connection", self._connection
        ), patch.object(
            transport,
            "_send_claim_record",
            side_effect=transport.FirewallClaimTransportError(
                "simulated transport timeout"
            ),
        ) as send_claim:
            sent = transport.send_pending_claims()

        self.assertEqual(sent["selected"], 1)
        self.assertEqual(sent["attempted"], 1)
        self.assertEqual(sent["unknown"], 1)
        send_claim.assert_called_once()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status, attempted_at FROM firewall_claim_outbox "
                "WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()

        self.assertEqual(row["status"], "unknown")
        self.assertTrue(row["attempted_at"])

        with patch.object(
            transport, "_connection", self._connection
        ), patch.object(
            transport,
            "_lookup_claim_record",
            return_value=self._lookup_response(),
        ) as lookup_claim, patch.object(
            transport, "_send_claim_record"
        ) as resend_claim, patch.object(
            transport.time, "time", return_value=CLAIMED_AT + 1
        ):
            reconciled = transport.reconcile_unknown_claims()

        self.assertEqual(reconciled["selected"], 1)
        self.assertEqual(reconciled["confirmed"], 1)
        self.assertEqual(reconciled["unknown"], 0)
        self.assertEqual(reconciled["failed"], 0)
        lookup_claim.assert_called_once()
        resend_claim.assert_not_called()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status, claimed_at, lease_expires_at, response_json "
                "FROM firewall_claim_outbox WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()

        self.assertEqual(row["status"], "claimed")
        self.assertEqual(row["claimed_at"], CLAIMED_AT)
        self.assertEqual(row["lease_expires_at"], CLAIMED_AT + 30)
        self.assertEqual(
            json.loads(row["response_json"])["claim"]["claim_id"],
            CLAIM_ID,
        )


if __name__ == "__main__":
    unittest.main()
PY
./venv/bin/python -c 'import ast,pathlib; p=pathlib.Path("tests/test_firewall_claim_transport_integration.py"); ast.parse(p.read_text()); print("AST_PARSE_PASS")' && ./venv/bin/python -m unittest tests.test_firewall_claim_transport_integration -v
