# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 4: Checking State Combinations
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_inspect_evidence.py")
s = p.read_text()

anchor = '''    if payload.get("effective_blocked") is not None:
        raise FirewallInspectEvidenceError("unsupported_effective_block_state")

    signature_text = envelope["signature"]
'''
replacement = '''    if payload.get("effective_blocked") is not None:
        raise FirewallInspectEvidenceError("unsupported_effective_block_state")

    if payload.get("authorization_state") not in {"active", "expired", "invalid"}:
        raise FirewallInspectEvidenceError("invalid_authorization_state")
    if payload.get("claim_state") not in {"active", "expired", "invalid"}:
        raise FirewallInspectEvidenceError("invalid_claim_state")

    firewall_state = payload.get("firewall_state")
    membership = payload.get("set_membership")
    candidate = payload.get("candidate_drop_rule")
    has_remaining = "remaining_seconds" in payload
    remaining = payload.get("remaining_seconds")

    if candidate is not None and type(candidate) is not bool:
        raise FirewallInspectEvidenceError("invalid_candidate_drop_rule")

    if firewall_state == "unavailable":
        if membership is not None or candidate is not None or has_remaining:
            raise FirewallInspectEvidenceError("inconsistent_unavailable_firewall_state")
    elif firewall_state == "set_absent":
        if membership is not False or candidate is not None or has_remaining:
            raise FirewallInspectEvidenceError("inconsistent_absent_firewall_state")
    elif firewall_state == "set_present":
        if type(membership) is not bool or not has_remaining:
            raise FirewallInspectEvidenceError("invalid_present_firewall_state")
        if remaining is not None and (type(remaining) is not int or remaining < 0):
            raise FirewallInspectEvidenceError("invalid_remaining_seconds")
        expected_membership = remaining is not None and remaining > 0
        if membership is not expected_membership:
            raise FirewallInspectEvidenceError("firewall_membership_expiry_mismatch")
    else:
        raise FirewallInspectEvidenceError("invalid_firewall_state")

    signature_text = envelope["signature"]
'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: verifier insertion anchor mismatch")
p.write_text(s.replace(anchor, replacement, 1))

p = Path("tests/test_firewall_inspect_evidence.py")
s = p.read_text()

anchor = '''            "mutated": False,
            "effective_blocked": None,
'''
replacement = '''            "mutated": False,
            "effective_blocked": None,
            "authorization_state": "active",
            "claim_state": "active",
            "firewall_state": "set_present",
            "set_membership": False,
            "candidate_drop_rule": True,
            "remaining_seconds": 0,
'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: test payload anchor mismatch")
s = s.replace(anchor, replacement, 1)

anchor = '''    def test_rejects_public_key_with_wrong_permissions(self):
'''
addition = '''    def test_rejects_invalid_authorization_state(self):
        payload = self.make_payload()
        payload["authorization_state"] = "unknown"
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_rejects_invalid_claim_state(self):
        payload = self.make_payload()
        payload["claim_state"] = "unclaimed"
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_rejects_invalid_firewall_state(self):
        payload = self.make_payload()
        payload["firewall_state"] = "unknown"
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_rejects_absent_set_with_membership_true(self):
        payload = self.make_payload()
        payload["firewall_state"] = "set_absent"
        payload["set_membership"] = True
        payload["candidate_drop_rule"] = None
        payload.pop("remaining_seconds")
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_rejects_membership_expiry_mismatch(self):
        payload = self.make_payload()
        payload["set_membership"] = True
        payload["remaining_seconds"] = 0
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_rejects_negative_remaining_seconds(self):
        payload = self.make_payload()
        payload["remaining_seconds"] = -1
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_accepts_set_absent_state(self):
        payload = self.make_payload()
        payload["firewall_state"] = "set_absent"
        payload["set_membership"] = False
        payload["candidate_drop_rule"] = None
        payload.pop("remaining_seconds")
        verified = self.verify(self.make_response(payload))
        self.assertEqual(verified["firewall_state"], "set_absent")

    def test_accepts_unavailable_state(self):
        payload = self.make_payload()
        payload["firewall_state"] = "unavailable"
        payload["set_membership"] = None
        payload["candidate_drop_rule"] = None
        payload.pop("remaining_seconds")
        verified = self.verify(self.make_response(payload))
        self.assertEqual(verified["firewall_state"], "unavailable")

'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: test insertion anchor mismatch")
p.write_text(s.replace(anchor, addition + anchor, 1))

print("Inspect state validation and tests added")
PY
