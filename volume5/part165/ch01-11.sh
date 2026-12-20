# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.6 Adding State Tests
# Run on: VM 230
# Script 11 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_outbox_state.py")
s = p.read_text()

old = '''    initialize_schema,
    mark_authorization_registered,
)'''
new = '''    initialize_schema,
    mark_authorization_expired,
    mark_authorization_registered,
)'''
assert s.count(old) == 1, "Expected import block not found"
s = s.replace(old, new, 1)

marker = '\\n\\nif __name__ == "__main__":'
assert s.count(marker) == 1, "Expected test module footer not found"

tests = '''

    def test_mark_expired_updates_pending_record(self):
        self.conn.execute("BEGIN IMMEDIATE")
        result = mark_authorization_expired(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.assertTrue(result)
        self.conn.commit()

        row = self.conn.execute(
            "SELECT status, token FROM firewall_authorization_outbox"
        ).fetchone()
        self.assertEqual(row["status"], "expired")
        self.assertEqual(row["token"], "stored-signed-token")
        self.assertEqual(get_pending_authorizations(self.conn), [])

    def test_exact_expiry_retry_is_idempotent(self):
        self.conn.execute("BEGIN IMMEDIATE")
        first = mark_authorization_expired(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.conn.commit()

        self.conn.execute("BEGIN IMMEDIATE")
        second = mark_authorization_expired(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
        )
        self.conn.commit()

        self.assertTrue(first)
        self.assertFalse(second)

    def test_expiry_digest_mismatch_is_rejected(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_expired(
                self.conn,
                operation_id=self.operation_id,
                request_digest="c" * 64,
            )
        self.conn.rollback()

    def test_expiry_requires_transaction(self):
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_expired(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
            )

    def test_registered_record_cannot_be_expired(self):
        self.conn.execute("BEGIN IMMEDIATE")
        mark_authorization_registered(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
            response_json=self.response,
            registered_at="2026-12-12T00:01:00Z",
        )
        self.conn.commit()

        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_expired(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
            )
        self.conn.rollback()
'''

p.write_text(s.replace(marker, tests + marker, 1))
print("Added five expiry-state tests.")
PY
