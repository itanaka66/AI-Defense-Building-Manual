# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 1: The Notification Service
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_claim_notification.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path

from app.services.firewall_claim_outbox import initialize_schema as initialize_claim_schema
from app.services.firewall_claim_notification import (
    enqueue_claim_notification,
    enqueue_due_claim_notifications,
    initialize_firewall_claim_notification_outbox,
)


class TestFirewallClaimNotification(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-claim-notification-"
        )
        self.db_path = Path(self.temp_dir.name) / "isolated.db"

        with sqlite3.connect(self.db_path) as conn:
            conn.execute("PRAGMA foreign_keys = ON")
            conn.execute("BEGIN IMMEDIATE")
            conn.execute("""
                CREATE TABLE firewall_authorization_outbox (
                    operation_id TEXT PRIMARY KEY
                )
            """)
            initialize_claim_schema(conn)
            conn.execute(
                "INSERT INTO firewall_authorization_outbox VALUES (?)",
                ("11111111-1111-4111-8111-111111111111",),
            )
            conn.execute("""
                INSERT INTO firewall_claim_outbox
                    (operation_id, request_digest, claim_id, status,
                     created_at, attempted_at)
                VALUES (?, ?, ?, 'unknown', ?, ?)
            """, (
                "11111111-1111-4111-8111-111111111111",
                "a" * 64,
                "22222222-2222-4222-8222-222222222222",
                "2026-12-19T10:00:00+00:00",
                "2026-12-19T10:00:00+00:00",
            ))
            conn.commit()

        initialize_firewall_claim_notification_outbox(self.db_path)

    def tearDown(self):
        self.temp_dir.cleanup()

    def enqueue_due(self, now):
        with sqlite3.connect(self.db_path) as conn:
            conn.row_factory = sqlite3.Row
            conn.execute("BEGIN IMMEDIATE")
            result = enqueue_due_claim_notifications(conn, now=now)
            conn.commit()
            return result

    def events(self):
        with sqlite3.connect(self.db_path) as conn:
            return conn.execute("""
                SELECT event_type, status
                FROM firewall_claim_notification_outbox
                ORDER BY id
            """).fetchall()

    def test_unknown_waits_for_grace_period_and_is_idempotent(self):
        early = self.enqueue_due("2026-12-19T10:00:59+00:00")
        self.assertEqual(early["claim_unknown"], 0)
        self.assertEqual(self.events(), [])

        due = self.enqueue_due("2026-12-19T10:01:00+00:00")
        self.assertEqual(due["claim_unknown"], 1)

        repeated = self.enqueue_due("2026-12-19T10:02:00+00:00")
        self.assertEqual(repeated["claim_unknown"], 0)
        self.assertEqual(len(self.events()), 1)

    def test_recovery_required_is_notified_immediately(self):
        with sqlite3.connect(self.db_path) as conn:
            conn.execute("""
                UPDATE firewall_claim_outbox
                SET status = 'recovery_required',
                    recovery_reason = 'test_recovery'
            """)

        result = self.enqueue_due("2026-12-19T10:00:01+00:00")
        self.assertEqual(result["claim_recovery_required"], 1)
        self.assertEqual(
            self.events(),
            [("claim_recovery_required", "pending")],
        )

    def test_claimed_after_unknown_creates_recovery_notification(self):
        with sqlite3.connect(self.db_path) as conn:
            conn.execute("BEGIN IMMEDIATE")
            enqueue_claim_notification(
                conn,
                claim_id="22222222-2222-4222-8222-222222222222",
                operation_id="11111111-1111-4111-8111-111111111111",
                event_type="claim_unknown",
                occurred_at="2026-12-19T10:00:00+00:00",
                payload={"attempted_at": "2026-12-19T10:00:00+00:00"},
            )
            conn.execute("""
                UPDATE firewall_claim_outbox
                SET status = 'claimed', claimed_at = 1797674400,
                    lease_expires_at = 1797674430
            """)
            conn.commit()

        result = self.enqueue_due("2026-12-19T10:02:00+00:00")
        self.assertEqual(result["claim_recovered_after_unknown"], 1)

        repeated = self.enqueue_due("2026-12-19T10:03:00+00:00")
        self.assertEqual(repeated["claim_recovered_after_unknown"], 0)
        self.assertEqual(
            [row[0] for row in self.events()],
            ["claim_unknown", "claim_recovered_after_unknown"],
        )

    def test_enqueue_uses_caller_transaction_and_rolls_back(self):
        with sqlite3.connect(self.db_path) as conn:
            conn.execute("BEGIN IMMEDIATE")
            enqueue_claim_notification(
                conn,
                claim_id="22222222-2222-4222-8222-222222222222",
                operation_id="11111111-1111-4111-8111-111111111111",
                event_type="claim_recovery_required",
                occurred_at="2026-12-19T10:00:00+00:00",
                payload={"reason": "test"},
            )
            conn.rollback()

        self.assertEqual(self.events(), [])

    def test_invalid_payload_is_rejected(self):
        with sqlite3.connect(self.db_path) as conn:
            conn.execute("BEGIN IMMEDIATE")
            with self.assertRaises(ValueError):
                enqueue_claim_notification(
                    conn,
                    claim_id="22222222-2222-4222-8222-222222222222",
                    operation_id="11111111-1111-4111-8111-111111111111",
                    event_type="claim_recovery_required",
                    occurred_at="2026-12-19T10:00:00+00:00",
                    payload={"invalid": float("nan")},
                )
            conn.rollback()


if __name__ == "__main__":
    unittest.main()
PY
