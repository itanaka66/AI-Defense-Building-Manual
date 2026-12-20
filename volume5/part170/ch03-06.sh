# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.3 Reconciliation
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); s=s.replace("import json\n", "import json\nfrom contextlib import contextmanager\n", 1); s=s.replace("from unittest.mock import patch\n", "from unittest.mock import MagicMock, patch\n", 1); anchor="\n\nif __name__ == \"__main__\":\n"; insert="""

class TestReconcileUnknownAuthorizations(unittest.TestCase):
    def setUp(self):
        self.record = {
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "jti": "a" * 64,
            "token": "test-token",
            "status": "unknown",
        }
        self.conn = MagicMock()

        @contextmanager
        def connection():
            yield self.conn

        self.connection = connection

    def remote_response(self, expires_at=200):
        return json.dumps({
            "ok": True,
            "action": "lookup",
            "operation_id": OPERATION_ID,
            "status": "authorized",
            "expires_at": expires_at,
            "request_digest": DIGEST,
            "authorization_jti": "a" * 64,
            "mutated": False,
        }, sort_keys=True, separators=(",", ":"))

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "get_unknown_authorizations")
    @patch.object(transport, "mark_authorization_registered")
    @patch.object(transport, "_connection")
    @patch.object(transport.time, "time", return_value=100)
    def test_success_registers_without_execution_or_authorize(
        self, mocked_time, connection, mark, get_unknown, lookup, send
    ):
        connection.side_effect = self.connection
        get_unknown.return_value = [self.record]
        lookup.return_value = self.remote_response(200)

        result = transport.reconcile_unknown_authorizations()

        self.assertEqual(result, {
            "selected": 1, "registered": 1, "unknown": 0, "failed": 0
        })
        mark.assert_called_once()
        self.assertEqual(mark.call_args.kwargs["operation_id"], OPERATION_ID)
        self.assertEqual(mark.call_args.kwargs["request_digest"], DIGEST)
        self.conn.execute.assert_called_once_with("BEGIN IMMEDIATE")
        self.conn.commit.assert_called_once()
        send.assert_not_called()

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "get_unknown_authorizations")
    @patch.object(transport, "mark_authorization_registered")
    @patch.object(transport, "_connection")
    @patch.object(transport.time, "time", return_value=200)
    def test_expired_remote_authorization_remains_unknown(
        self, mocked_time, connection, mark, get_unknown, lookup, send
    ):
        connection.side_effect = self.connection
        get_unknown.return_value = [self.record]
        lookup.return_value = self.remote_response(200)

        result = transport.reconcile_unknown_authorizations()

        self.assertEqual(result, {
            "selected": 1, "registered": 0, "unknown": 1, "failed": 1
        })
        mark.assert_not_called()
        self.conn.execute.assert_not_called()
        self.conn.commit.assert_not_called()
        send.assert_not_called()

    @patch.object(transport, "_send_record")
    @patch.object(transport, "_lookup_record", side_effect=transport.FirewallAuthorizationTransportError("lookup failed"))
    @patch.object(transport, "get_unknown_authorizations")
    @patch.object(transport, "mark_authorization_registered")
    @patch.object(transport, "_connection")
    def test_lookup_failure_preserves_unknown(
        self, connection, mark, get_unknown, lookup, send
    ):
        connection.side_effect = self.connection
        get_unknown.return_value = [self.record]

        result = transport.reconcile_unknown_authorizations()

        self.assertEqual(result, {
            "selected": 1, "registered": 0, "unknown": 1, "failed": 1
        })
        mark.assert_not_called()
        self.conn.execute.assert_not_called()
        self.conn.commit.assert_not_called()
        send.assert_not_called()

    @patch.object(transport, "_lookup_record")
    @patch.object(transport, "get_unknown_authorizations", return_value=[])
    @patch.object(transport, "_connection")
    def test_empty_queue_performs_no_lookup_or_registration(
        self, connection, get_unknown, lookup
    ):
        result = transport.reconcile_unknown_authorizations()

        self.assertEqual(result, {
            "selected": 0, "registered": 0, "unknown": 0, "failed": 0
        })
        lookup.assert_not_called()
        connection.assert_called_once()
"""; assert s.count(anchor)==1; s=s.replace(anchor,insert+anchor,1); p.write_text(s); print("UPDATED: four reconciliation tests added")'
