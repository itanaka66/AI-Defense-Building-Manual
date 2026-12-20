# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 179 — Chapter 1: States in the Lookup Response
# Section: 1.1 Adding Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
needle = '''    def test_accepts_exact_lookup_response(self):
        result = json.loads(self.verify(self.response()))
        self.assertEqual(result["authorization_jti"], "test-jti")
'''
addition = needle + '''
    def test_accepts_explicit_expired_lookup_response(self):
        result = json.loads(self.verify(self.response(status="expired")))
        self.assertEqual(result["status"], "expired")

    def test_rejects_unknown_lookup_status(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(self.response(status="unknown"))
'''
if s.count(needle) != 1:
    raise SystemExit("Test insertion point mismatch; no change made")
if "test_accepts_explicit_expired_lookup_response" in s:
    raise SystemExit("Regression tests already present; no change made")
p.write_text(s.replace(needle, addition))
print("ADDED: expired and unknown lookup-status regression tests")
PY
