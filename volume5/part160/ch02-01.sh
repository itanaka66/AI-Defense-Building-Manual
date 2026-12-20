# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 2: Tests and DB Initialization
# Section: 2.1 Outbox Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_authorization_outbox.py <<'PY'
import sqlite3
import unittest

from app.services.firewall_authorization_outbox import (
    AuthorizationOutboxError,
    enqueue_authorization,
    initialize_schema,
)


class TestFirewallAuthorizationOutbox(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.conn.execute(
            "INSERT INTO execution_records (execution_id) VALUES (?)",
            ("22222222-2222-4222-8222-222222222222",),
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_schema(self.conn)

        self.record = {
            "operation_id": "11111111-1111-4111-8111-111111111111",
            "execution_id": "22222222-2222-4222-8222-222222222222",
            "jti": "a" * 64,
            "token": "signed-token-example",
            "request_digest": "b" * 64,
            "created_at": "2026-12-12T00:00:00Z",
        }

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def enqueue(self, **overrides):
        values = dict(self.record)
        values.update(overrides)
        return enqueue_authorization(self.conn, **values)

    def test_enqueue_and_exact_retry_are_idempotent(self):
        first = self.enqueue()
        second = self.enqueue()
        self.assertEqual(first, second)
        self.assertEqual(first["status"], "pending")
        self.assertTrue(self.conn.in_transaction)

    def test_same_operation_with_different_token_is_rejected(self):
        self.enqueue()
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(token="different-token")

    def test_same_operation_with_different_digest_is_rejected(self):
        self.enqueue()
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(request_digest="c" * 64)

    def test_jti_reuse_for_another_operation_is_rejected(self):
        self.enqueue()
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(
                operation_id="33333333-3333-4333-8333-333333333333",
                execution_id="22222222-2222-4222-8222-222222222222",
                jti="d" * 64,
            )

    def test_enqueue_without_transaction_is_rejected(self):
        self.conn.rollback()
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue()

    def test_schema_initialization_without_transaction_is_rejected(self):
        self.conn.rollback()
        with self.assertRaises(AuthorizationOutboxError):
            initialize_schema(self.conn)

    def test_invalid_jti_is_rejected(self):
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(jti="INVALID")

    def test_invalid_uuid_is_rejected(self):
        with self.assertRaises(AuthorizationOutboxError):
            self.enqueue(operation_id="not-a-uuid")


if __name__ == "__main__":
    unittest.main()
PY
