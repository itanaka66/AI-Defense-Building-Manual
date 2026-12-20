# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 3: Tests
# Section: 3.2 Unit Tests
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_transport.py"); s=p.read_text(); start=s.index("class TestFirewallAuthorizationTokenExpiry("); end=s.index("class TestFirewallAuthorizationSSHTransport(", start); block="""class TestFirewallAuthorizationTokenExpiry(unittest.TestCase):
    def token(self, payload, signature="test-signature"):
        return json.dumps({"payload": payload, "signature": signature}, separators=(",", ":"))

    def test_reads_positive_integer_expiry(self):
        self.assertEqual(transport._token_expiry(self.token({"token_expires_at": 2000000000})), 2000000000)

    def test_rejects_malformed_json_and_duplicate_keys(self):
        q = chr(34)
        duplicate = "{" + q + "payload" + q + ":{" + q + "token_expires_at" + q + ":1000," + q + "token_expires_at" + q + ":2000}," + q + "signature" + q + ":" + q + "x" + q + "}"
        nan_value = "{" + q + "payload" + q + ":{" + q + "token_expires_at" + q + ":NaN}," + q + "signature" + q + ":" + q + "x" + q + "}"
        for token in ("{", duplicate, nan_value):
            with self.subTest(token=token):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._token_expiry(token)

    def test_rejects_invalid_envelope_and_payload(self):
        values = ("[]", json.dumps({"payload": {}, "signature": "x", "extra": 1}), json.dumps({"payload": None, "signature": "x"}))
        for token in values:
            with self.subTest(token=token):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._token_expiry(token)

    def test_rejects_non_positive_or_non_integer_expiry(self):
        for expiry in (0, -1, True, 1000.0, "1000", None):
            with self.subTest(expiry=expiry):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._token_expiry(self.token({"token_expires_at": expiry}))

    def test_rejects_empty_or_oversized_token(self):
        for token in ("", "x" * 4097):
            with self.subTest(size=len(token)):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._token_expiry(token)


"""; p.write_text(s[:start]+block+s[end:])'
