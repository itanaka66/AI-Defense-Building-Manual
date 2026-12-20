# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 231 — Chapter 2: Time Inversion and Invalid JSON
# Run on: VM 230
# Script 5 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

source = Path("app/services/firewall_claim_outbox.py")
tests = Path("tests/test_firewall_claim_outbox.py")

s = source.read_text()
old = '''    try:
        json.loads(response_json)
    except (ValueError, TypeError) as exc:
        raise FirewallClaimOutboxError("Invalid claim response JSON") from exc
'''
new = '''    def reject_duplicate_keys(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise ValueError("Duplicate JSON key")
            result[key] = value
        return result

    def reject_nonstandard_constant(value):
        raise ValueError("Non-standard JSON constant")

    try:
        parsed_response = json.loads(
            response_json,
            object_pairs_hook=reject_duplicate_keys,
            parse_constant=reject_nonstandard_constant,
        )
    except (ValueError, TypeError) as exc:
        raise FirewallClaimOutboxError("Invalid claim response JSON") from exc
    if not isinstance(parsed_response, dict):
        raise FirewallClaimOutboxError("Invalid claim response JSON")
'''
if s.count(old) != 1:
    raise SystemExit("Source target mismatch; no files changed")

t = tests.read_text()
marker = '''    def test_recovery_from_claimed_state_is_rejected(self):
'''
addition = '''    def test_mark_claimed_rejects_nonstandard_json_constants(self):
        for invalid_json in ("NaN", "Infinity", "-Infinity", '{"value": NaN}'):
            with self.subTest(response_json=invalid_json):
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
                        response_json=invalid_json, now=2000000001,
                    )
                self.c.rollback()

    def test_mark_claimed_rejects_duplicate_json_keys(self):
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
                response_json='{"claim_id":"a","claim_id":"b"}',
                now=2000000001,
            )
        self.c.rollback()

'''
if t.count(marker) != 1:
    raise SystemExit("Test insertion point mismatch; no files changed")

source.write_text(s.replace(old, new))
tests.write_text(t.replace(marker, addition + marker))
print("STRICT_CLAIM_JSON_VALIDATION_UPDATED")
PY
