# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 2: Querying and Settling on VM 230
# Section: 2.1 Adding the Process
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_claim_reconciliation.py <<'PY'
import json
import unittest
from contextlib import contextmanager
from unittest.mock import MagicMock, patch

from app.services import firewall_claim_transport as transport


OPERATION_ID = "11111111-1111-4111-8111-111111111111"
CLAIM_ID = "22222222-2222-4222-8222-222222222222"
DIGEST = "a" * 64


def record():
    return {
        "operation_id": OPERATION_ID,
        "request_digest": DIGEST,
        "claim_id": CLAIM_ID,
        "status": "unknown",
    }


def response(found=True):
    return {
        "ok": True,
        "action": "claim_lookup",
        "found": found,
        "operation_id": OPERATION_ID,
        "request_digest": DIGEST,
        "claim": (
            {
                "claim_id": CLAIM_ID,
                "claimed_at": 2000000000,
                "lease_expires_at": 2000000030,
            }
            if found else None
        ),
        "database_mutated": False,
        "firewall_mutated": False,
    }


class TestClaimLookupVerification(unittest.TestCase):
    def test_accepts_matching_claim(self):
        raw = json.dumps(response()).encode()
        result = transport._verify_claim_lookup_response(raw, record())
        self.assertEqual(json.loads(result), response())

    def test_accepts_operation_without_claim(self):
        raw = json.dumps(response(False)).encode()
        result = transport._verify_claim_lookup_response(raw, record())
        self.assertIsNone(json.loads(result)["claim"])

    def test_rejects_identity_mutation_and_invalid_lease(self):
        cases = (
            dict(operation_id="33333333-3333-4333-8333-333333333333"),
            dict(request_digest="b" * 64),
            dict(database_mutated=True),
            dict(firewall_mutated=True),
            dict(claim={"claim_id": CLAIM_ID, "claimed_at": 1, "lease_expires_at": 32}),
        )
        for changes in cases:
            with self.subTest(changes=changes):
                item = response()
                item.update(changes)
                with self.assertRaises(transport.FirewallClaimTransportError):
                    transport._verify_claim_lookup_response(
                        json.dumps(item).encode(), record()
                    )


class TestReconcileUnknownClaims(unittest.TestCase):
    def setUp(self):
        self.conn = MagicMock()

        @contextmanager
        def connection():
            yield self.conn

        self.connection = connection

    @patch("app.services.firewall_claim_transport.mark_claimed", return_value=True)
    @patch("app.services.firewall_claim_transport._lookup_claim_record")
    @patch("app.services.firewall_claim_transport.get_unknown_claims")
    @patch("app.services.firewall_claim_transport._connection")
    def test_matching_remote_claim_is_confirmed(
        self, connection, get_unknown, lookup, mark_claimed
    ):
        connection.side_effect = lambda: self.connection()
        get_unknown.return_value = [record()]
        lookup.return_value = json.dumps(response(), separators=(",", ":"))

        with patch.object(transport.time, "time", return_value=2000000001):
            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["confirmed"], 1)
        self.assertEqual(result["unknown"], 0)
        self.assertEqual(result["failed"], 0)
        mark_claimed.assert_called_once()
        self.assertEqual(
            mark_claimed.call_args.kwargs["claim_id"], CLAIM_ID
        )
        self.assertEqual(mark_claimed.call_args.kwargs["now"], 2000000001)
        self.assertEqual(self.conn.execute.call_args.args[0], "BEGIN IMMEDIATE")
        self.conn.commit.assert_called_once()

    @patch("app.services.firewall_claim_transport.mark_claimed")
    @patch("app.services.firewall_claim_transport._lookup_claim_record")
    @patch("app.services.firewall_claim_transport.get_unknown_claims")
    @patch("app.services.firewall_claim_transport._connection")
    def test_missing_remote_claim_stays_unknown_without_retry(
        self, connection, get_unknown, lookup, mark_claimed
    ):
        connection.side_effect = lambda: self.connection()
        get_unknown.return_value = [record()]
        lookup.return_value = json.dumps(response(False))

        with patch.object(transport, "_send_claim_record") as send:
            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["not_found"], 1)
        self.assertEqual(result["unknown"], 1)
        self.assertEqual(result["failed"], 0)
        mark_claimed.assert_not_called()
        send.assert_not_called()
        self.assertEqual(connection.call_count, 1)

    @patch("app.services.firewall_claim_transport._lookup_claim_record")
    @patch("app.services.firewall_claim_transport.get_unknown_claims")
    @patch("app.services.firewall_claim_transport._connection")
    def test_lookup_failure_stays_unknown_without_retry(
        self, connection, get_unknown, lookup
    ):
        connection.side_effect = lambda: self.connection()
        get_unknown.return_value = [record()]
        lookup.side_effect = transport.FirewallClaimTransportError("timeout")

        with patch.object(transport, "_send_claim_record") as send:
            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["unknown"], 1)
        self.assertEqual(result["failed"], 1)
        lookup.assert_called_once()
        send.assert_not_called()

    @patch("app.services.firewall_claim_transport.mark_claimed", return_value=False)
    @patch("app.services.firewall_claim_transport._lookup_claim_record")
    @patch("app.services.firewall_claim_transport.get_unknown_claims")
    @patch("app.services.firewall_claim_transport._connection")
    def test_expired_lease_is_reported(
        self, connection, get_unknown, lookup, mark_claimed
    ):
        connection.side_effect = lambda: self.connection()
        get_unknown.return_value = [record()]
        lookup.return_value = json.dumps(response())

        with patch.object(transport.time, "time", return_value=2000000030):
            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["expired"], 1)
        self.assertEqual(result["confirmed"], 0)
        mark_claimed.assert_called_once()

    def test_invalid_limit_rejected_before_database_access(self):
        with patch.object(transport, "_connection") as connection:
            for limit in (0, 101, True, 1.5):
                with self.subTest(limit=limit):
                    with self.assertRaises(transport.FirewallClaimTransportError):
                        transport.reconcile_unknown_claims(limit=limit)
            connection.assert_not_called()


if __name__ == "__main__":
    unittest.main()
PY
./venv/bin/python -m unittest tests.test_firewall_claim_reconciliation -v
