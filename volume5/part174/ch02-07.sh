# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.3 Adding Tests for the expired Response
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); unit_anchor="    @patch.object(transport, \"_send_record\")\n    @patch.object(transport, \"_lookup_record\", side_effect=transport.FirewallAuthorizationTransportError(\"lookup failed\"))\n    @patch.object(transport, \"get_unknown_authorizations\")"; unit_test="""    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "get_unknown_authorizations")
    @patch.object(transport, "mark_unknown_authorization_expired")
    @patch.object(transport, "mark_authorization_registered")
    @patch.object(transport, "_connection")
    @patch.object(transport.time, "time", return_value=200)
    def test_explicit_remote_expired_transitions_unknown_to_expired(
        self, mocked_time, connection, mark_registered, mark_expired,
        get_unknown, lookup, send
    ):
        connection.side_effect = self.connection
        get_unknown.return_value = [self.record]
        lookup.return_value = self.remote_response(200, status="expired")

        result = transport.reconcile_unknown_authorizations()

        self.assertEqual(result, {
            "selected": 1, "registered": 0, "expired": 1,
            "unknown": 0, "failed": 0,
        })
        mark_expired.assert_called_once_with(
            self.conn, operation_id=OPERATION_ID, request_digest=DIGEST
        )
        mark_registered.assert_not_called()
        self.conn.execute.assert_called_once_with("BEGIN IMMEDIATE")
        self.conn.commit.assert_called_once()
        send.assert_not_called()

"""; integ_anchor="    @patch.object(transport, \"_send_record\")\n    @patch.object(transport, \"_lookup_record\", side_effect=transport.FirewallAuthorizationTransportError(\"lookup failed\"))\n    @patch.object(transport, \"_connection\")\n    def test_lookup_failure_keeps_database_state_unknown"; integ_test="""    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "_connection")
    @patch.object(transport.time, "time", return_value=200)
    def test_explicit_remote_expired_persists_expired_state(
        self, mocked_time, connection, lookup, send
    ):
        connection.side_effect = self.connection
        lookup.return_value = self.remote_response(200, status="expired")

        result = transport.reconcile_unknown_authorizations()

        row = self.conn.execute(
            "SELECT status, response_json, registered_at "
            "FROM firewall_authorization_outbox WHERE operation_id = ?",
            (OPERATION_ID,),
        ).fetchone()
        self.assertEqual(result, {
            "selected": 1, "registered": 0, "expired": 1,
            "unknown": 0, "failed": 0,
        })
        self.assertEqual(row["status"], "expired")
        self.assertIsNone(row["response_json"])
        self.assertIsNone(row["registered_at"])
        send.assert_not_called()

"""; assert s.count(unit_anchor)==1 and s.count(integ_anchor)==1, "Insertion anchors mismatch; no changes made"; s=s.replace(unit_anchor,unit_test+unit_anchor).replace(integ_anchor,integ_test+integ_anchor); p.write_text(s); print("ADDED_EXPLICIT_EXPIRED_TESTS: 2")'
