# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 1: Rolling Back Registration Together
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
marker = '\nif __name__ == "__main__":\n'
if source.count(marker) != 1:
    raise SystemExit("EXPECTED_SINGLE_INSERT_MARKER_NOT_FOUND")

test = '''
    def test_claim_enqueue_failure_rolls_back_authorization_registration(self):
        with self.connection_factory() as conn:
            conn.execute("BEGIN IMMEDIATE")
            transport.claim_pending_authorization(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
            )
            conn.commit()

        with patch.object(
            transport,
            "enqueue_claim",
            side_effect=transport.FirewallClaimOutboxError(
                "simulated claim enqueue failure"
            ),
        ):
            with self.assertRaises(transport.FirewallClaimOutboxError):
                with self.connection_factory() as conn:
                    conn.execute("BEGIN IMMEDIATE")
                    transport._register_authorization_and_enqueue_claim(
                        conn,
                        operation_id=OPERATION_ID,
                        request_digest=DIGEST,
                        response_json=self.response().decode("utf-8"),
                        registered_at="2026-12-19T00:00:00Z",
                    )
                    conn.commit()

        record = self.read_record()
        self.assertEqual(record["status"], "unknown")
        self.assertIsNone(record["registered_at"])
        self.assertIsNone(record["response_json"])
        self.assertEqual(self.read_claims(), [])

'''
path.write_text(source.replace(marker, "\n" + test + marker))
print("AUTH_CLAIM_ATOMICITY_TEST_ADDED")
PY
