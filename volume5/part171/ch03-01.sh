# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 3: Tests for Reconciliation Failures
# Section: 3.1 lookup Failure
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); marker="\n\nif __name__ == \"__main__\":"; addition="""

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record", side_effect=transport.FirewallAuthorizationTransportError("lookup failed"))
    @patch.object(transport, "_connection")
    def test_lookup_failure_keeps_database_state_unknown(
        self, connection, lookup, send
    ):
        connection.side_effect = self.connection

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
"""; assert s.count(marker)==1 and "test_lookup_failure_keeps_database_state_unknown" not in s; p.write_text(s.replace(marker, addition+marker)); print("TEST ADDED")'
