# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 1: Validating the lookup Response
# Section: 1.1 Adding Tests First
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()

assert "class TestFirewallAuthorizationLookupResponse" not in s
anchor = "\n\nclass TestFirewallAuthorizationTokenExpiry(unittest.TestCase):\n"
assert s.count(anchor) == 1

block = '''

class TestFirewallAuthorizationLookupResponse(unittest.TestCase):
    def verify(self, body, jti="test-jti"):
        return transport._verify_lookup_response(
            body,
            operation_id=OPERATION_ID,
            request_digest=DIGEST,
            authorization_jti=jti,
        )

    def response(self, **overrides):
        value = {
            "ok": True,
            "action": "lookup",
            "operation_id": OPERATION_ID,
            "status": "authorized",
            "expires_at": 1797033900,
            "request_digest": DIGEST,
            "authorization_jti": "test-jti",
            "mutated": False,
        }
        value.update(overrides)
        return json.dumps(value, separators=(",", ":")).encode()

    def test_accepts_exact_lookup_response(self):
        result = json.loads(self.verify(self.response()))
        self.assertEqual(result["authorization_jti"], "test-jti")

    def test_rejects_wrong_jti(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(self.response(authorization_jti="wrong-jti"))

    def test_rejects_wrong_operation_or_digest(self):
        for changes in (
            {"operation_id": "99999999-9999-4999-8999-999999999999"},
            {"request_digest": "c" * 64},
        ):
            with self.subTest(changes=changes):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    self.verify(self.response(**changes))

    def test_rejects_non_authorized_or_mutated_response(self):
        for changes in (
            {"status": "active"},
            {"mutated": True},
        ):
            with self.subTest(changes=changes):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    self.verify(self.response(**changes))

    def test_rejects_extra_fields_and_invalid_json(self):
        for body in (
            self.response(extra="unexpected"),
            b'{"ok":true,"action":"lookup","x":NaN}',
            b'{"ok":true,"ok":false}',
        ):
            with self.subTest(body=body):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    self.verify(body)
'''

s = s.replace(anchor, block + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: five lookup response test cases added")
PY
