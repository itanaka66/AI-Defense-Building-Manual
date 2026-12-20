# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 235 — Chapter 1: Claim Boundary Tests
# Run on: LXC401
# Script 3 of chapter 1 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/test_executor_production_inspect.py")
s = p.read_text()

if "CLAIM_UNSET = object()" in s:
    raise SystemExit("ABORT: sentinel already exists")
if "def invoke(self, snapshot=None, key_available=True, claim=None):" not in s:
    raise SystemExit("ABORT: invoke signature mismatch")
if "        if claim is not None:\n            self.record[\"claim\"] = claim\n" not in s:
    raise SystemExit("ABORT: claim assignment block mismatch")

s = s.replace(
    'KEY_ID = "lxc401-inspect-ed25519-v1"\n',
    'KEY_ID = "lxc401-inspect-ed25519-v1"\nCLAIM_UNSET = object()\n',
    1,
)
s = s.replace(
    "def invoke(self, snapshot=None, key_available=True, claim=None):",
    "def invoke(self, snapshot=None, key_available=True, claim=CLAIM_UNSET):",
    1,
)
s = s.replace(
    '        if claim is not None:\n            self.record["claim"] = claim\n',
    '        if claim is not CLAIM_UNSET:\n            self.record["claim"] = claim\n',
    1,
)

anchor = "    def test_missing_signing_key_fails_closed(self):\n"
tests = '''    def test_missing_claim_rejected_before_snapshot(self):
        code, result = self.invoke(
            snapshot=dict(self.snapshot),
            claim=None,
        )
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "claim_binding_mismatch")
        self.assertEqual(self.snapshot_calls, [])

    def test_malformed_claim_rejected_before_snapshot(self):
        code, result = self.invoke(
            snapshot=dict(self.snapshot),
            claim="malformed",
        )
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "claim_binding_mismatch")
        self.assertEqual(self.snapshot_calls, [])

    def test_expired_claim_returns_signed_expired_state(self):
        now = int(time.time())
        claim = {
            "claim_id": CLAIM_ID,
            "claimed_at": now - 60,
            "lease_expires_at": now - 1,
        }
        code, result = self.invoke(
            snapshot=dict(self.snapshot),
            claim=claim,
        )
        self.assertEqual(code, 0)
        self.assertEqual(self.verify(result)["claim_state"], "expired")

    def test_future_claimed_at_returns_signed_invalid_state(self):
        now = int(time.time())
        claim = {
            "claim_id": CLAIM_ID,
            "claimed_at": now + 60,
            "lease_expires_at": now + 300,
        }
        code, result = self.invoke(
            snapshot=dict(self.snapshot),
            claim=claim,
        )
        self.assertEqual(code, 0)
        self.assertEqual(self.verify(result)["claim_state"], "invalid")

'''
if anchor not in s:
    raise SystemExit("ABORT: test insertion anchor not found")

s = s.replace(anchor, tests + anchor, 1)
p.write_text(s)
print("CLAIM_BOUNDARY_TESTS_ADDED")
PY
