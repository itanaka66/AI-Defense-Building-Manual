# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 182 — Chapter 2: Rejection Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path

p = Path("tests/test_firewall_authorization_outbox.py")
s = p.read_text()
anchor = "    def test_duplicate_json_key_is_rejected(self):\n"
addition = """    def test_invalid_signature_encodings_are_rejected(self):
        invalid_signatures = (None, "", "%%%=", __import__("base64").b64encode(b"x" * 63).decode("ascii"))
        for signature in invalid_signatures:
            with self.subTest(signature=repr(signature)):
                envelope = json.loads(self.record["token"])
                envelope["signature"] = signature
                token = json.dumps(envelope, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
                with self.assertRaises(AuthorizationOutboxError):
                    self.enqueue(token=token)

"""
if s.count(anchor) != 1:
    raise SystemExit("Outbox insertion anchor mismatch")
s = s.replace(anchor, addition + anchor)
p.write_text(s)

p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
anchor = "class TestFirewallAuthorizationLookupSSHTransport(unittest.TestCase):\n"
addition = """class TestFirewallAuthorizationTokenSignature(unittest.TestCase):
    def test_rejects_invalid_signature_encodings(self):
        import base64

        invalid_signatures = (None, "", "%%%=", base64.b64encode(b"x" * 63).decode("ascii"))
        for signature in invalid_signatures:
            with self.subTest(signature=repr(signature)):
                token = json.dumps(
                    {"payload": PAYLOAD, "signature": signature},
                    sort_keys=True, separators=(",", ":"), ensure_ascii=False,
                )
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._verify_token_record(
                        token,
                        operation_id=OPERATION_ID,
                        request_digest=DIGEST,
                        expected_jti=JTI,
                    )


"""
if s.count(anchor) != 1:
    raise SystemExit("Transport insertion anchor mismatch")
s = s.replace(anchor, addition + anchor)
p.write_text(s)
print("UPDATED: malformed signature rejection tests added to Outbox and Transport")
'
