# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 2: Invalid Strings in the Authorization Queue
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_outbox.py")
s = p.read_text()
needle = '    def test_same_operation_with_different_token_is_rejected(self):\n'
test = '''    def test_enqueue_rejects_invalid_unicode_token(self):
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token=chr(0xD800))

'''
if s.count(needle) != 1:
    raise SystemExit("Unexpected enqueue test insertion point")
p.write_text(s.replace(needle, test + needle, 1))

p = Path("tests/test_firewall_authorization_outbox_state.py")
s = p.read_text()
needle = '    def test_mark_registered_requires_transaction(self):\n'
test = '''    def test_mark_registered_rejects_invalid_unicode_response(self):
        self.conn.execute("BEGIN IMMEDIATE")
        claim_pending_authorization(
            self.conn,
            operation_id=self.operation_id,
            request_digest=self.request_digest,
        )
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_registered(
                self.conn,
                operation_id=self.operation_id,
                request_digest=self.request_digest,
                response_json=chr(0xD800),
                registered_at="2026-12-12T00:01:00Z",
            )
        self.conn.rollback()

'''
if s.count(needle) != 1:
    raise SystemExit("Unexpected registration test insertion point")
p.write_text(s.replace(needle, test + needle, 1))

print("AUTHORIZATION_OUTBOX_UTF8_TESTS_ADDED")
PY
