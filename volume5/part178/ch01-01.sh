# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 1: Table Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_lifecycle.py <<'PY'
import sqlite3
import unittest

from app.services.firewall_authorization_outbox import initialize_schema as initialize_outbox
from app.services.firewall_lifecycle import (
    FirewallLifecycleError,
    initialize_schema as initialize_lifecycle,
)


class TestFirewallLifecycleSchema(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.conn.execute(
            "INSERT INTO execution_records VALUES (?)",
            ("22222222-2222-4222-8222-222222222222",),
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_outbox(self.conn)
        self.conn.execute(
            """
            INSERT INTO firewall_authorization_outbox
                (operation_id, execution_id, jti, token, request_digest,
                 status, created_at)
            VALUES (?, ?, ?, ?, ?, 'pending', ?)
            """,
            (
                "11111111-1111-4111-8111-111111111111",
                "22222222-2222-4222-8222-222222222222",
                "a" * 64,
                "test-token",
                "b" * 64,
                "2026-12-13T00:00:00Z",
            ),
        )
        initialize_lifecycle(self.conn)
        self.conn.commit()

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def test_initialization_is_idempotent(self):
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_lifecycle(self.conn)
        initialize_lifecycle(self.conn)
        self.conn.commit()
        tables = {
            row[0]
            for row in self.conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            )
        }
        self.assertIn("firewall_lifecycle", tables)
        self.assertIn("firewall_lifecycle_events", tables)

    def test_initialization_requires_transaction(self):
        with self.assertRaises(FirewallLifecycleError):
            initialize_lifecycle(self.conn)

    def test_valid_lifecycle_record_and_event(self):
        self.conn.execute(
            """
            INSERT INTO firewall_lifecycle
                (operation_id, request_digest, status, created_at, updated_at)
            VALUES (?, ?, 'pending', ?, ?)
            """,
            (
                "11111111-1111-4111-8111-111111111111",
                "b" * 64,
                "2026-12-13T00:00:00Z",
                "2026-12-13T00:00:00Z",
            ),
        )
        self.conn.execute(
            """
            INSERT INTO firewall_lifecycle_events
                (event_id, operation_id, from_status, to_status,
                 event_type, actor_principal_id, details_json, occurred_at)
            VALUES (?, ?, NULL, 'pending', 'created', 'test-principal', '{}', ?)
            """,
            (
                "33333333-3333-4333-8333-333333333333",
                "11111111-1111-4111-8111-111111111111",
                "2026-12-13T00:00:00Z",
            ),
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM firewall_lifecycle_events"
            ).fetchone()[0],
            1,
        )

    def test_orphan_lifecycle_record_rejected(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                """
                INSERT INTO firewall_lifecycle
                    (operation_id, request_digest, status, created_at, updated_at)
                VALUES (?, ?, 'pending', ?, ?)
                """,
                (
                    "44444444-4444-4444-8444-444444444444",
                    "b" * 64,
                    "2026-12-13T00:00:00Z",
                    "2026-12-13T00:00:00Z",
                ),
            )

    def test_invalid_status_rejected(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                """
                INSERT INTO firewall_lifecycle
                    (operation_id, request_digest, status, created_at, updated_at)
                VALUES (?, ?, 'blocked', ?, ?)
                """,
                (
                    "11111111-1111-4111-8111-111111111111",
                    "b" * 64,
                    "2026-12-13T00:00:00Z",
                    "2026-12-13T00:00:00Z",
                ),
            )

    def test_invalid_digest_length_rejected(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                """
                INSERT INTO firewall_lifecycle
                    (operation_id, request_digest, status, created_at, updated_at)
                VALUES (?, ?, 'pending', ?, ?)
                """,
                (
                    "11111111-1111-4111-8111-111111111111",
                    "short",
                    "2026-12-13T00:00:00Z",
                    "2026-12-13T00:00:00Z",
                ),
            )

    def test_invalid_event_json_rejected(self):
        self.conn.execute(
            """
            INSERT INTO firewall_lifecycle
                (operation_id, request_digest, status, created_at, updated_at)
            VALUES (?, ?, 'pending', ?, ?)
            """,
            (
                "11111111-1111-4111-8111-111111111111",
                "b" * 64,
                "2026-12-13T00:00:00Z",
                "2026-12-13T00:00:00Z",
            ),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                """
                INSERT INTO firewall_lifecycle_events
                    (event_id, operation_id, to_status, event_type,
                     actor_principal_id, details_json, occurred_at)
                VALUES (?, ?, 'pending', 'created', 'test-principal', '{bad', ?)
                """,
                (
                    "33333333-3333-4333-8333-333333333333",
                    "11111111-1111-4111-8111-111111111111",
                    "2026-12-13T00:00:00Z",
                ),
            )

    def test_empty_event_principal_rejected(self):
        self.conn.execute(
            """
            INSERT INTO firewall_lifecycle
                (operation_id, request_digest, status, created_at, updated_at)
            VALUES (?, ?, 'pending', ?, ?)
            """,
            (
                "11111111-1111-4111-8111-111111111111",
                "b" * 64,
                "2026-12-13T00:00:00Z",
                "2026-12-13T00:00:00Z",
            ),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                """
                INSERT INTO firewall_lifecycle_events
                    (event_id, operation_id, to_status, event_type,
                     actor_principal_id, details_json, occurred_at)
                VALUES (?, ?, 'pending', 'created', '', '{}', ?)
                """,
                (
                    "33333333-3333-4333-8333-333333333333",
                    "11111111-1111-4111-8111-111111111111",
                    "2026-12-13T00:00:00Z",
                ),
            )

    def test_foreign_key_integrity(self):
        self.assertEqual(
            self.conn.execute("PRAGMA foreign_key_check").fetchall(),
            [],
        )


if __name__ == "__main__":
    unittest.main()
PY
