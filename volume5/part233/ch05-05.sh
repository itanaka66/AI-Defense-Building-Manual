# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 5: Adding Tests
# Run on: VM 230
# Script 5 of chapter 5 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_claim_notification.py")
s = p.read_text()
s = s.replace(
    "    initialize_firewall_claim_notification_outbox,\n",
    "    initialize_firewall_claim_notification_outbox,\n"
    "    claim_due_firewall_claim_notifications,\n"
    "    mark_firewall_claim_notification_sent,\n"
    "    mark_firewall_claim_notification_failed,\n",
)
marker = '''    def test_invalid_payload_is_rejected(self):
'''
addition = '''    def create_pending_delivery(self):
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
            conn.commit()

    def test_delivery_lease_and_token_confirmation(self):
        self.create_pending_delivery()
        now = "2026-12-19T10:01:00+00:00"
        claimed = claim_due_firewall_claim_notifications(
            self.db_path, now, limit=1, lease_seconds=120
        )
        self.assertEqual(len(claimed), 1)
        event = claimed[0]
        self.assertEqual(event["status"], "sending")
        self.assertEqual(event["attempts"], 1)

        self.assertFalse(
            mark_firewall_claim_notification_sent(
                self.db_path, event["id"], "wrong-token", now
            )
        )
        self.assertTrue(
            mark_firewall_claim_notification_sent(
                self.db_path, event["id"], event["lease_token"], now
            )
        )
        self.assertFalse(
            mark_firewall_claim_notification_sent(
                self.db_path, event["id"], event["lease_token"], now
            )
        )

    def test_delivery_retry_backoff_and_dead_letter(self):
        self.create_pending_delivery()
        first = claim_due_firewall_claim_notifications(
            self.db_path, "2026-12-19T10:01:00+00:00", limit=1
        )[0]

        status = mark_firewall_claim_notification_failed(
            self.db_path, first["id"], first["lease_token"],
            "smtp_runtimeerror", "2026-12-19T10:01:00+00:00",
            max_attempts=2, base_delay_seconds=30,
        )
        self.assertEqual(status, "pending")

        too_early = claim_due_firewall_claim_notifications(
            self.db_path, "2026-12-19T10:01:29+00:00", limit=1
        )
        self.assertEqual(too_early, [])

        second = claim_due_firewall_claim_notifications(
            self.db_path, "2026-12-19T10:01:30+00:00", limit=1
        )[0]
        self.assertEqual(second["attempts"], 2)

        status = mark_firewall_claim_notification_failed(
            self.db_path, second["id"], second["lease_token"],
            "smtp_runtimeerror", "2026-12-19T10:01:30+00:00",
            max_attempts=2, base_delay_seconds=30,
        )
        self.assertEqual(status, "dead_letter")

        with sqlite3.connect(self.db_path) as conn:
            row = conn.execute(
                "SELECT status, attempts, lease_token "
                "FROM firewall_claim_notification_outbox WHERE id = ?",
                (second["id"],),
            ).fetchone()
        self.assertEqual(row, ("dead_letter", 2, None))

    def test_expired_delivery_lease_can_be_reclaimed(self):
        self.create_pending_delivery()
        first = claim_due_firewall_claim_notifications(
            self.db_path, "2026-12-19T10:01:00+00:00", limit=1,
            lease_seconds=10,
        )[0]
        second = claim_due_firewall_claim_notifications(
            self.db_path, "2026-12-19T10:01:11+00:00", limit=1
        )[0]

        self.assertEqual(second["id"], first["id"])
        self.assertEqual(second["attempts"], 2)
        self.assertNotEqual(second["lease_token"], first["lease_token"])
        self.assertFalse(
            mark_firewall_claim_notification_sent(
                self.db_path, first["id"], first["lease_token"],
                "2026-12-19T10:01:12+00:00",
            )
        )

'''
if marker not in s:
    raise SystemExit("Test insertion point not found; no changes made")
if "test_delivery_retry_backoff_and_dead_letter" in s:
    raise SystemExit("Delivery lifecycle tests already exist")
p.write_text(s.replace(marker, addition + marker, 1))
print("CLAIM_NOTIFICATION_DELIVERY_TESTS_ADDED")
PY
