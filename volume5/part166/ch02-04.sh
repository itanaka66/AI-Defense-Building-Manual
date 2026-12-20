# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 2: Adjusting the Tests
# Section: 2.2 Integration Test for Expiry Just Before Sending
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport_integration.py"); s=p.read_text(); anchor="\n\nif __name__ == \"__main__\":\n"; test="""\n\n    @patch.object(transport, \"_connection\")\n    @patch.object(transport.subprocess, \"run\")\n    @patch.object(transport.time, \"time\")\n    def test_token_expiring_before_ssh_is_marked_expired_without_ssh(self, clock, run, connection):\n        connection.side_effect = self.connection_factory\n        clock.side_effect = [1999999999, 2000000000]\n\n        result = transport.send_pending_authorizations()\n\n        self.assertEqual(result, {\"selected\": 1, \"registered\": 0, \"failed\": 0})\n        run.assert_not_called()\n        record = self.read_record()\n        self.assertEqual(record[\"status\"], \"expired\")\n        self.assertEqual(record[\"token\"], TOKEN)\n        self.assertIsNone(record[\"registered_at\"])\n        self.assertIsNone(record[\"response_json\"])\n"""; assert s.count(anchor)==1, "test insertion anchor mismatch"; p.write_text(s.replace(anchor,test+anchor,1)); print("Added pre-SSH token-expiry race integration test")'
