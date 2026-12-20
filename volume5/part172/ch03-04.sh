# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.4 Adding a Recovery Test
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
from pathlib import Path
p=Path("tests/test_firewall_authorization_transport.py")
s=p.read_text()
anchor="    @patch.object(transport, \"_send_record\")\n    @patch.object(transport, \"_lookup_record\")\n    @patch.object(transport, \"_connection\")\n    @patch.object(transport.time, \"time\", return_value=200)\n    def test_expired_lookup_keeps_database_state_unknown("
test="""    def test_send_success_commit_failure_recovers_without_resend(self):
        class FailingSecondCommitConnection(sqlite3.Connection):
            commit_count = 0

            def commit(self):
                type(self).commit_count += 1
                if type(self).commit_count == 2:
                    raise sqlite3.OperationalError(
                        "injected registration commit failure"
                    )
                return super().commit()

        failing_conn = sqlite3.connect(
            ":memory:", factory=FailingSecondCommitConnection
        )
        failing_conn.row_factory = sqlite3.Row
        self.conn.backup(failing_conn)

        @contextmanager
        def failing_connection():
            with failing_conn:
                yield failing_conn

        sends = MagicMock(return_value=valid_response())
        lookups = MagicMock(return_value=self.remote_response(200))

        with patch.object(
            transport, "_connection", side_effect=failing_connection
        ), patch.object(
            transport, "_send_record", sends
        ), patch.object(
            transport, "_lookup_record", lookups
        ), patch.object(
            transport, "_token_expiry", return_value=2000
        ), patch.object(
            transport.time, "time", return_value=100
        ):
            send_result = transport.send_pending_authorizations()
            row_after_send = failing_conn.execute(
                "SELECT status, response_json, registered_at "
                "FROM firewall_authorization_outbox WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()

            reconcile_result = transport.reconcile_unknown_authorizations()

        row_after_reconcile = failing_conn.execute(
            "SELECT status, response_json, registered_at "
            "FROM firewall_authorization_outbox WHERE operation_id = ?",
            (OPERATION_ID,),
        ).fetchone()

        self.assertEqual(send_result, {
            "selected": 1, "claimed": 1, "registered": 0,
            "expired": 0, "unknown": 1, "failed": 1,
        })
        self.assertEqual(row_after_send["status"], "unknown")
        self.assertIsNone(row_after_send["response_json"])
        self.assertIsNone(row_after_send["registered_at"])
        self.assertEqual(reconcile_result, {
            "selected": 1, "registered": 1, "unknown": 0, "failed": 0,
        })
        self.assertEqual(row_after_reconcile["status"], "registered")
        self.assertTrue(row_after_reconcile["response_json"])
        self.assertTrue(row_after_reconcile["registered_at"])
        sends.assert_called_once()
        lookups.assert_called_once()
        self.assertFalse(failing_conn.in_transaction)
        failing_conn.close()

"""
if anchor not in s:
    raise SystemExit("INSERT_ANCHOR_NOT_FOUND; file unchanged")
if "test_send_success_commit_failure_recovers_without_resend" in s:
    raise SystemExit("TEST_ALREADY_EXISTS; file unchanged")
p.write_text(s.replace(anchor,test+anchor,1))
print("TEST_ADDED")
'
