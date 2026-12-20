# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 231 — Chapter 4: Invalid Strings
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && /opt/ai-defense-manager/venv/bin/python3 - <<'PY'
from pathlib import Path

source = Path("app/services/firewall_claim_outbox.py")
s = source.read_text()
old = '''    if (not isinstance(response_json, str) or not response_json
            or len(response_json.encode("utf-8")) > 4096):
        raise FirewallClaimOutboxError("Invalid claim response")
'''
new = '''    if not isinstance(response_json, str) or not response_json:
        raise FirewallClaimOutboxError("Invalid claim response")
    try:
        response_bytes = response_json.encode("utf-8")
    except UnicodeEncodeError as exc:
        raise FirewallClaimOutboxError("Invalid claim response encoding") from exc
    if len(response_bytes) > 4096:
        raise FirewallClaimOutboxError("Invalid claim response")
'''
assert s.count(old) == 1
source.write_text(s.replace(old, new))

test_file = Path("tests/test_firewall_claim_outbox.py")
t = test_file.read_text()
anchor = '''    def test_mark_claimed_rejects_invalid_response_json(self):
'''
test = '''    def test_mark_claimed_rejects_invalid_unicode_response(self):
        self.c.execute("BEGIN IMMEDIATE")
        claim_pending(
            self.c, operation_id=self.op,
            request_digest=self.digest,
            attempted_at="2026-12-15T00:01:00Z",
        )
        with self.assertRaises(FirewallClaimOutboxError):
            mark_claimed(
                self.c, operation_id=self.op,
                request_digest=self.digest, claim_id=self.cid,
                claimed_at=2000000000, lease_expires_at=2000000030,
                response_json=chr(0xD800), now=2000000001,
            )
        self.c.rollback()

'''
assert t.count(anchor) == 1
test_file.write_text(t.replace(anchor, test + anchor))
print("UTF8_VALIDATION_SOURCE_AND_TEST_UPDATED")
PY
