# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 3: Tests for Reconciliation Failures
# Section: 3.2 Commit Failure
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); marker="\n\nif __name__ == \"__main__\":\n"; test="""

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport.time, "time", return_value=100)
    def test_commit_failure_rolls_back_registered_state(
        self, mocked_time, lookup, send
    ):
        class FailingCommitConnection(sqlite3.Connection):
            def commit(self):
                raise sqlite3.OperationalError("injected commit failure")

        failing_conn = sqlite3.connect(
            ":memory:", factory=FailingCommitConnection
        )
        self.conn.backup(failing_conn)
        lookup.return_value = self.remote_response(200)

        @contextmanager
        def failing_connection():
            with failing_conn:
                yield failing_conn

        with patch.object(
            transport, "_connection", side_effect=failing_connection
        ):
            result = transport.reconcile_unknown_authorizations()

        row = failing_conn.execute(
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
        self.assertFalse(failing_conn.in_transaction)
        send.assert_not_called()
        failing_conn.close()
"""
if marker not in s: raise SystemExit("insertion marker not found")
if "test_commit_failure_rolls_back_registered_state" in s: raise SystemExit("test already exists")
p.write_text(s.replace(marker, test+marker, 1))
print("ADDED: commit failure rollback integration test")
'
