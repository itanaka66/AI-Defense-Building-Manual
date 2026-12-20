# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 231 — Chapter 3: Reconciliation Integration Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_claim_transport_integration.py")
s = p.read_text()

marker = '\n\nif __name__ == "__main__":\n'
addition = '''

    def _lookup_not_found_response(self):
        return json.dumps(
            {
                "ok": True,
                "action": "claim_lookup",
                "found": False,
                "operation_id": OPERATION_ID,
                "request_digest": DIGEST,
                "claim": None,
                "database_mutated": False,
                "firewall_mutated": False,
            },
            sort_keys=True,
            separators=(",", ":"),
        )

    def test_reconcile_not_found_keeps_unknown_without_resend(self):
        with patch.object(
            transport, "_connection", self._connection
        ), patch.object(
            transport,
            "_lookup_claim_record",
            return_value=self._lookup_not_found_response(),
        ) as lookup, patch.object(
            transport, "_send_claim_record"
        ) as resend:
            with self._connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                claim_outbox.claim_pending(
                    conn,
                    operation_id=OPERATION_ID,
                    request_digest=DIGEST,
                    attempted_at="2026-12-16T00:01:00+00:00",
                )
                conn.commit()

            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["not_found"], 1)
        self.assertEqual(result["unknown"], 1)
        self.assertEqual(result["failed"], 0)
        lookup.assert_called_once()
        resend.assert_not_called()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status FROM firewall_claim_outbox WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
        self.assertEqual(row["status"], "unknown")

    def test_reconcile_expired_lease_requires_recovery(self):
        with patch.object(
            transport, "_connection", self._connection
        ), patch.object(
            transport,
            "_lookup_claim_record",
            return_value=self._lookup_response(),
        ) as lookup, patch.object(
            transport, "_send_claim_record"
        ) as resend, patch.object(
            transport.time, "time", return_value=CLAIMED_AT + 30
        ):
            with self._connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                claim_outbox.claim_pending(
                    conn,
                    operation_id=OPERATION_ID,
                    request_digest=DIGEST,
                    attempted_at="2026-12-16T00:01:00+00:00",
                )
                conn.commit()

            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["expired"], 1)
        self.assertEqual(result["unknown"], 0)
        self.assertEqual(result["failed"], 0)
        lookup.assert_called_once()
        resend.assert_not_called()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status, recovery_reason, claimed_at, lease_expires_at "
                "FROM firewall_claim_outbox WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
        self.assertEqual(row["status"], "recovery_required")
        self.assertEqual(
            row["recovery_reason"],
            "claim_lease_expired_before_confirmation",
        )
        self.assertIsNone(row["claimed_at"])
        self.assertIsNone(row["lease_expires_at"])

    def test_reconcile_invalid_lookup_json_keeps_unknown(self):
        with patch.object(
            transport, "_connection", self._connection
        ), patch.object(
            transport,
            "_lookup_claim_record",
            return_value='{"ok":NaN}',
        ) as lookup, patch.object(
            transport, "_send_claim_record"
        ) as resend:
            with self._connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                claim_outbox.claim_pending(
                    conn,
                    operation_id=OPERATION_ID,
                    request_digest=DIGEST,
                    attempted_at="2026-12-16T00:01:00+00:00",
                )
                conn.commit()

            result = transport.reconcile_unknown_claims()

        self.assertEqual(result["unknown"], 1)
        self.assertEqual(result["failed"], 1)
        lookup.assert_called_once()
        resend.assert_not_called()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status FROM firewall_claim_outbox WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
        self.assertEqual(row["status"], "unknown")
'''

if s.count(marker) != 1:
    raise SystemExit("Insertion point mismatch; no change made")

p.write_text(s.replace(marker, addition + marker))
print("CLAIM_TRANSPORT_INTEGRATION_TESTS_UPDATED")
PY
