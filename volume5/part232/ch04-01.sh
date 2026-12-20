# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 4: Reconciling Authorizations with an Unknown Response
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
marker = '\n\nif __name__ == "__main__":'
assert source.count(marker) == 1
assert "test_reconcile_authorized_registers_and_enqueues_claim" not in source

addition = '''

    def _set_authorization_unknown(self):
        with sqlite3.connect(self.db_path) as conn:
            conn.execute(
                "UPDATE firewall_authorization_outbox SET status = 'unknown' "
                "WHERE operation_id = ?",
                (OPERATION_ID,),
            )

    def _lookup_response(self, status="authorized", **overrides):
        value = {
            "ok": True,
            "action": "lookup",
            "operation_id": OPERATION_ID,
            "status": status,
            "expires_at": PAYLOAD["block_expires_at"],
            "request_digest": DIGEST,
            "authorization_jti": JTI,
            "mutated": False,
        }
        value.update(overrides)
        return json.dumps(
            value, sort_keys=True, separators=(",", ":"),
            ensure_ascii=False, allow_nan=False,
        )

    def test_reconcile_authorized_registers_and_enqueues_claim(self):
        self._set_authorization_unknown()
        with patch.object(
            transport, "_connection", self.connection_factory
        ), patch.object(
            transport, "_lookup_record", return_value=self._lookup_response()
        ) as lookup, patch.object(
            transport.time, "time", return_value=1790000000
        ):
            result = transport.reconcile_unknown_authorizations()

        self.assertEqual(
            result,
            {"selected": 1, "registered": 1, "expired": 0,
             "unknown": 0, "failed": 0},
        )
        lookup.assert_called_once()
        record = self.read_record()
        self.assertEqual(record["status"], "registered")
        self.assertIsNotNone(record["registered_at"])
        self.assertIsNotNone(record["response_json"])
        claims = self.read_claims()
        self.assertEqual(len(claims), 1)
        self.assertEqual(claims[0]["status"], "pending")
        self.assertEqual(claims[0]["request_digest"], DIGEST)

    def test_reconcile_expired_marks_authorization_expired(self):
        self._set_authorization_unknown()
        with patch.object(
            transport, "_connection", self.connection_factory
        ), patch.object(
            transport, "_lookup_record",
            return_value=self._lookup_response(status="expired"),
        ) as lookup, patch.object(
            transport.time, "time",
            return_value=PAYLOAD["block_expires_at"],
        ):
            result = transport.reconcile_unknown_authorizations()

        self.assertEqual(
            result,
            {"selected": 1, "registered": 0, "expired": 1,
             "unknown": 0, "failed": 0},
        )
        lookup.assert_called_once()
        record = self.read_record()
        self.assertEqual(record["status"], "expired")
        self.assertIsNone(record["registered_at"])
        self.assertIsNone(record["response_json"])
        self.assertEqual(self.read_claims(), [])

    def test_reconcile_invalid_lookup_or_digest_keeps_unknown(self):
        self._set_authorization_unknown()
        invalid_digest_response = self._lookup_response(
            request_digest="f" * 64
        ).encode("utf-8")
        lookup_stdout = [b'{"ok":NaN}']

        def verify_lookup(record):
            return transport._verify_lookup_response(
                lookup_stdout[0],
                operation_id=record["operation_id"],
                request_digest=record["request_digest"],
                authorization_jti=record["jti"],
                expected_block_expires_at=PAYLOAD["block_expires_at"],
            )

        with patch.object(
            transport, "_connection", self.connection_factory
        ), patch.object(
            transport, "_lookup_record", side_effect=verify_lookup
        ) as lookup:
            for invalid_response in (
                b'{"ok":NaN}',
                invalid_digest_response,
            ):
                with self.subTest(response=invalid_response[:24]):
                    lookup_stdout[0] = invalid_response
                    result = transport.reconcile_unknown_authorizations()
                    self.assertEqual(
                        result,
                        {"selected": 1, "registered": 0, "expired": 0,
                         "unknown": 1, "failed": 1},
                    )
                    self.assertEqual(self.read_record()["status"], "unknown")
                    self.assertEqual(self.read_claims(), [])

        self.assertEqual(lookup.call_count, 2)
'''

path.write_text(source.replace(marker, addition + marker))
print("AUTHORIZATION_RECONCILE_INTEGRATION_TESTS_ADDED")
PY
