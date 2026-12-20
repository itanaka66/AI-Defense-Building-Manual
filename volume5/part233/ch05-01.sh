# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 5: Adding Tests
# Run on: VM 230
# Script 1 of chapter 5 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_smtp_notification.py")
s = p.read_text()
marker = '''    def test_invalid_status_rejected(self):
'''
addition = '''    def test_claim_unknown_message_contains_claim_details(self):
        import json

        event = {
            "event_type": "claim_unknown",
            "claim_id": "claim-test-001",
            "operation_id": "operation-test-001",
            "occurred_at": "2026-12-19T12:00:00+00:00",
            "payload": json.dumps({
                "details": {"reason": "response_not_confirmed"}
            }),
        }
        msg = build_message(
            event, "aidm@example.test", "ops@example.test"
        )

        self.assertIn("Claim response unconfirmed", msg["Subject"])
        self.assertIn("claim-test-001", msg.get_content())
        self.assertIn("operation-test-001", msg.get_content())
        self.assertIn("response_not_confirmed", msg.get_content())

    def test_claim_recovery_message_contains_event_type(self):
        import json

        event = {
            "event_type": "claim_recovery_required",
            "claim_id": "claim-test-002",
            "operation_id": "operation-test-002",
            "occurred_at": "2026-12-19T12:00:00+00:00",
            "payload": json.dumps({"details": {"reason": "lease_expired"}}),
        }
        msg = build_message(
            event, "aidm@example.test", "ops@example.test"
        )

        self.assertIn("Claim requires recovery", msg["Subject"])
        self.assertIn("lease_expired", msg.get_content())

'''
if marker not in s:
    raise SystemExit("Expected SMTP test insertion point not found")
if "test_claim_unknown_message_contains_claim_details" in s:
    raise SystemExit("Claim SMTP tests already exist")
p.write_text(s.replace(marker, addition + marker, 1))
print("SMTP_CLAIM_TESTS_ADDED")
PY
