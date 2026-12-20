# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 3: Tests for Mismatched Authorizations
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_outbox.py")
s = p.read_text()
start = s.index("    def test_duplicate_json_key_is_rejected(self):")
end = s.index("    def test_enqueue_without_transaction_is_rejected(self):", start)
new = """    def test_duplicate_json_key_is_rejected(self):
        token, _ = make_token(
            self.record["operation_id"], self.record["jti"]
        )
        token = token.replace(
            "\\\\\\"signature\\\\\\":", "\\\\\\"payload\\\\\\":"
        )
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=token)

    def test_invalid_json_constant_is_rejected(self):
        token, _ = make_token(
            self.record["operation_id"], self.record["jti"]
        )
        token = token.replace(
            "\\\\"token_expires_at\\\\":2000000000",
            "\\\\"token_expires_at\\\\":NaN",
        )
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=token)

"""
s = s[:start] + new + s[end:]
p.write_text(s)
print("FIXED: malformed JSON test fixture quoting")
'
