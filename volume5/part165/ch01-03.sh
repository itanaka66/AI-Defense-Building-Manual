# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.2 Writing the Migration Test First
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_authorization_outbox_migration.py <<'PY'
import sqlite3
import unittest

from app.services.firewall_authorization_outbox import (
    AuthorizationOutboxError,
    initialize_schema,
)


EXECUTION_ID = "22222222-2222-4222-8222-222222222222"
OPERATION_ID = "11111111-1111-4111-8111-111111111111"


LEGACY_SCHEMA = """
CREATE TABLE firewall_authorization_outbox (
    operation_id TEXT PRIMARY KEY,
    execution_id TEXT NOT NULL UNIQUE,
    jti TEXT NOT NULL UNIQUE,
    token TEXT NOT NULL,
    request_digest TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK(status IN ('pending', 'registered')),
    created_at TEXT NOT NULL,
    registered_at TEXT,
    response_json TEXT,
    FOREIGN KEY(execution_id)
        REFERENCES execution_records(execution_id)
);
CREATE INDEX idx_firewall_authorization_outbox_status
ON firewall_authorization_outbox(status, created_at);
"""


class TestFirewallAuthorizationOutboxMigration(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.conn.execute(
            "INSERT INTO execution_records VALUES (?)", (EXECUTION_ID,)
        )
        self.conn.executescript(LEGACY_SCHEMA)
        self.conn.execute(
            """
            INSERT INTO firewall_authorization_outbox (
                operation_id, execution_id, jti, token, request_digest,
                status, created_at, registered_at, response_json
            ) VALUES (?, ?, ?, ?, ?, 'registered', ?, ?, ?)
            """,
            (
                OPERATION_ID,
                EXECUTION_ID,
                "a" * 64,
                "signed-token",
                "b" * 64,
                "2026-12-12T00:00:00Z",
                "2026-12-12T00:01:00Z",
                '{"ok":true}',
            ),
        )
        self.conn.commit()

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def migrate(self):
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_schema(self.conn)

    def test_migrates_legacy_schema_and_preserves_registered_record(self):
        self.migrate()

        row = self.conn.execute(
            "SELECT * FROM firewall_authorization_outbox"
        ).fetchone()
        self.assertEqual(row["operation_id"], OPERATION_ID)
        self.assertEqual(row["execution_id"], EXECUTION_ID)
        self.assertEqual(row["jti"], "a" * 64)
        self.assertEqual(row["token"], "signed-token")
        self.assertEqual(row["request_digest"], "b" * 64)
        self.assertEqual(row["status"], "registered")
        self.assertEqual(row["registered_at"], "2026-12-12T00:01:00Z")
        self.assertEqual(row["response_json"], '{"ok":true}')
        self.assertEqual(
            self.conn.execute("PRAGMA foreign_key_check").fetchall(), []
        )
        sql = self.conn.execute(
            "SELECT sql FROM sqlite_master "
            "WHERE type='table' AND name='firewall_authorization_outbox'"
        ).fetchone()["sql"]
        self.assertIn("'expired'", sql)
        self.assertTrue(self.conn.in_transaction)

    def test_migration_is_idempotent(self):
        self.migrate()
        self.conn.commit()

        self.migrate()
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM firewall_authorization_outbox"
            ).fetchone()[0],
            1,
        )
        self.assertEqual(
            self.conn.execute("PRAGMA foreign_key_check").fetchall(), []
        )

    def test_migration_preserves_caller_transaction_on_rollback(self):
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_schema(self.conn)
        self.conn.rollback()

        sql = self.conn.execute(
            "SELECT sql FROM sqlite_master "
            "WHERE type='table' AND name='firewall_authorization_outbox'"
        ).fetchone()["sql"]
        self.assertIn("'registered'", sql)
        self.assertNotIn("'expired'", sql)

    def test_schema_rejects_invalid_status_after_migration(self):
        self.migrate()
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                """
                UPDATE firewall_authorization_outbox
                SET status='invalid'
                WHERE operation_id=?
                """,
                (OPERATION_ID,),
            )


if __name__ == "__main__":
    unittest.main()
PY
