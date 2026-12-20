# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 1: Adding Retrieval and Registration Functions to the Outbox
# Section: 1.3 State Tests
# Run on: VM 230
# Script 5 of chapter 1 in this part

cat > /opt/ai-defense-manager/tests/test_firewall_authorization_outbox_state.py <<'PY'
import json
import sqlite3
import unittest

from app.services.firewall_authorization_outbox import (
    AuthorizationOutboxError,
    enqueue_authorization,
    get_pending_authorizations,
    initialize_schema,
    mark_authorization_registered,
)


class TestFirewallAuthorizationOutboxState(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.execution_id = "22222222-2222-4222-8222-222222222222"
        self.operation_id = "11111111-1111-4111-8111-111111111111"
        self.conn.execute(
            "INSERT INTO execution_records (execution_id) VALUES (?)",
            (self.execution_id,),
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_schema(self.conn)
        enqueue_authorization(
            self.conn,
            operation_id=self.operation_id,
            execution_id=self.execution_id,
            jti="a" * 64,
            token="stored-signed-token",
            request_digest="b" * 64,
            created_at="2026-12-12T00:00:00Z",
        )
        self.conn.commit()

        self.response = json.dumps(
            {
                "ok": True,
                "action": "authorize",
                "operation_id": self.operation_id,
                "status": "authorized",
                "expires_at": 1797033900,
                "request_digest": "b" * 64,
                "mutated": False,
            },
            sort_keys=True,
            separators=(",", ":"),
        )

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def test_get_pending_returns_exact_stored_token(self):
        rows = get_pending_authorizations(self.conn)
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["token"], "stored-signed-token")
        self.assertEqual(rows[0]["status"], "pending")

    def test_get_pending_rejects_invalid_limit(self):
        for limit in (0, 101, True, "10"):
            with self.subTest(limit=limit):
                with self.assertRaises(AuthorizationOutboxError):
                    get_pending_authorizations(self.conn, limit=limit)

    def test_mark_registered_updates_pending_record(self):
        self.conn.execute("BEGIN IMMEDIATE")
        result = mark_authorization_registered(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
            response_json=self.response,
            registered_at="2026-12-12T00:01:00Z",
        )
        self.assertTrue(result)
        self.conn.commit()

        row = self.conn.execute(
            "SELECT status, response_json FROM firewall_authorization_outbox"
        ).fetchone()
        self.assertEqual(row["status"], "registered")
        self.assertEqual(row["response_json"], self.response)
        self.assertEqual(get_pending_authorizations(self.conn), [])

    def test_exact_registration_retry_is_idempotent(self):
        self.conn.execute("BEGIN IMMEDIATE")
        first = mark_authorization_registered(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
            response_json=self.response,
            registered_at="2026-12-12T00:01:00Z",
        )
        self.conn.commit()

        self.conn.execute("BEGIN IMMEDIATE")
        second = mark_authorization_registered(
            self.conn,
            operation_id=self.operation_id,
            request_digest="b" * 64,
            response_json=self.response,
            registered_at="2026-12-12T00:02:00Z",
        )
        self.conn.commit()

        self.assertTrue(first)
        self.assertFalse(second)

    def test_digest_mismatch_is_rejected(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_registered(
                self.conn,
                operation_id=self.operation_id,
                request_digest="c" * 64,
                response_json=self.response,
                registered_at="2026-12-12T00:01:00Z",
            )
        self.conn.rollback()

    def test_different_response_after_registration_is_rejected(self):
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
            mark_authorization_registered(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
                response_json='{"different":true}',
                registered_at="2026-12-12T00:02:00Z",
            )
        self.conn.rollback()

    def test_mark_registered_requires_transaction(self):
        with self.assertRaises(AuthorizationOutboxError):
            mark_authorization_registered(
                self.conn,
                operation_id=self.operation_id,
                request_digest="b" * 64,
                response_json=self.response,
                registered_at="2026-12-12T00:01:00Z",
            )


if __name__ == "__main__":
    unittest.main()
PY
