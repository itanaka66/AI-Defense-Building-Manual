# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.4 Integration Tests with Real SQLite
# Run on: VM 230
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); s=s.replace("from contextlib import contextmanager\n", "from contextlib import contextmanager\nimport sqlite3\n", 1); anchor="\n\nif __name__ == \"__main__\":\n"; insert="""

class TestReconcileUnknownOutboxIntegration(unittest.TestCase):
    def setUp(self):
        from app.services.firewall_authorization_outbox import (
            claim_pending_authorization,
            enqueue_authorization,
            initialize_schema,
        )
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.execution_id = "22222222-2222-4222-8222-222222222222"
        self.conn.execute(
            "INSERT INTO execution_records VALUES (?)", (self.execution_id,)
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_schema(self.conn)
        enqueue_authorization(
            self.conn,
            operation_id=OPERATION_ID,
            execution_id=self.execution_id,
            jti="a" * 64,
            token="stored-token",
            request_digest=DIGEST,
            created_at="2026-12-12T00:00:00Z",
        )
        claim_pending_authorization(
            self.conn,
            operation_id=OPERATION_ID,
            request_digest=DIGEST,
        )
        self.conn.commit()

        @contextmanager
        def connection():
            yield self.conn
        self.connection = connection

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def remote_response(self, expiry):
        return json.dumps({
            "ok": True,
            "action": "lookup",
            "operation_id": OPERATION_ID,
            "status": "authorized",
            "expires_at": expiry,
            "request_digest": DIGEST,
            "authorization_jti": "a" * 64,
            "mutated": False,
        }, sort_keys=True, separators=(",", ":"))

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "_connection")
    @patch.object(transport.time, "time", return_value=100)
    def test_verified_lookup_persists_registered_state(
        self, mocked_time, connection, lookup, send
    ):
        connection.side_effect = self.connection
        lookup.return_value = self.remote_response(200)

        result = transport.reconcile_unknown_authorizations()

        row = self.conn.execute(
            "SELECT status, response_json, registered_at "
            "FROM firewall_authorization_outbox WHERE operation_id = ?",
            (OPERATION_ID,),
        ).fetchone()
        self.assertEqual(result, {
            "selected": 1, "registered": 1, "unknown": 0, "failed": 0
        })
        self.assertEqual(row["status"], "registered")
        self.assertEqual(json.loads(row["response_json"])["authorization_jti"], "a" * 64)
        self.assertTrue(row["registered_at"])
        send.assert_not_called()

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "_connection")
    @patch.object(transport.time, "time", return_value=200)
    def test_expired_lookup_keeps_database_state_unknown(
        self, mocked_time, connection, lookup, send
    ):
        connection.side_effect = self.connection
        lookup.return_value = self.remote_response(200)

        result = transport.reconcile_unknown_authorizations()

        row = self.conn.execute(
            "SELECT status, response_json, registered_at "
            "FROM firewall_authorization_outbox WHERE operation_id = ?",
            (OPERATION_ID,),
        ).fetchone()
        self.assertEqual(result, {
            "selected": 1, "registered": 0, "unknown": 1, "failed": 1
        })
        self.assertEqual(row["status"], "unknown")
        self.assertIsNone(row["response_json"])
        self.assertIsNone(row["registered_at"])
        send.assert_not_called()
"""; assert s.count(anchor)==1; s=s.replace(anchor,insert+anchor,1); p.write_text(s); print("UPDATED: two real SQLite reconciliation integration tests added")'
