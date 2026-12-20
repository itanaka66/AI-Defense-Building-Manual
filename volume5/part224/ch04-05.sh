# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 4: Checking State Combinations
# Run on: VM 230
# Script 5 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/tests/test_firewall_inspect_evidence.py")
s = p.read_text()
anchor = '''    def test_rejects_invalid_claim_state(self):
        payload = self.make_payload()
        payload["claim_state"] = "unclaimed"
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

'''
addition = '''    def test_rejects_non_string_authorization_state(self):
        for value in ([], {}):
            with self.subTest(value=value):
                payload = self.make_payload()
                payload["authorization_state"] = value
                with self.assertRaises(verifier.FirewallInspectEvidenceError):
                    self.verify(self.make_response(payload))

    def test_rejects_non_string_claim_state(self):
        for value in ([], {}):
            with self.subTest(value=value):
                payload = self.make_payload()
                payload["claim_state"] = value
                with self.assertRaises(verifier.FirewallInspectEvidenceError):
                    self.verify(self.make_response(payload))

'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: expected test insertion point mismatch")
p.write_text(s.replace(anchor, anchor + addition))
print("Non-string state rejection tests added")
PY
