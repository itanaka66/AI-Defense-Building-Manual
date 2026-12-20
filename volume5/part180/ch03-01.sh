# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 3: Tests for Mismatched Authorizations
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_outbox.py")
s = p.read_text()
needle = """    def test_enqueue_without_transaction_is_rejected(self):
"""
addition = """    def test_token_operation_id_mismatch_is_rejected(self):
        token, digest = make_token(
            "33333333-3333-4333-8333-333333333333",
            self.record["jti"],
        )
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=token, request_digest=digest)

    def test_token_jti_mismatch_is_rejected(self):
        token, digest = make_token(
            self.record["operation_id"],
            "d" * 64,
        )
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=token, request_digest=digest)

    def test_token_payload_digest_mismatch_is_rejected(self):
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(request_digest="c" * 64)

    def test_duplicate_json_key_is_rejected(self):
        token = (
            "{\\\\"payload\\\\":{\\\\"operation_id\\\\":"
            + json.dumps(self.record["operation_id"])
            + ",\\\\"jti\\\\":"
            + json.dumps(self.record["jti"])
            + ",\\\\"token_expires_at\\\\":2000000000,"
            + "\\\\"block_expires_at\\\\":1797033900},"
            + "\\\\"payload\\\\":{},\\\\"signature\\\\":\\\\"test\\\\"}"
        )
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=token)

    def test_invalid_json_constant_is_rejected(self):
        token = (
            "{\\\\"payload\\\\":{\\\\"operation_id\\\\":"
            + json.dumps(self.record["operation_id"])
            + ",\\\\"jti\\\\":"
            + json.dumps(self.record["jti"])
            + ",\\\\"token_expires_at\\\\":NaN,"
            + "\\\\"block_expires_at\\\\":1797033900},"
            + "\\\\"signature\\\\":\\\\"test\\\\"}"
        )
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=token)

"""
assert needle in s
s = s.replace(needle, addition + needle, 1)
p.write_text(s)
print("ADDED: five negative token-consistency tests")
'
