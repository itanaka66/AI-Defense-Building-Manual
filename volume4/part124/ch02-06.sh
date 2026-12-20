# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.3 Tests for Claiming and Completion
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add normal-case and old-lease rejection tests for mark_notification_sent
# Changes: only the shadow's tests/test_notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

needle = '\n\nif __name__ == "__main__":\n'
if source.count(needle) != 1:
    raise SystemExit("Expected test insertion point was not found uniquely")

addition = '''

class TestNotificationOutboxSent(unittest.TestCase):
    def _create_sending_event(self, db_path):
        notification_outbox.initialize_notification_outbox(db_path)
        conn = sqlite3.connect(str(db_path))
        try:
            conn.execute(
                """
                INSERT INTO notification_outbox
                    (event_key, event_type, dependency, previous_status,
                     current_status, occurred_at, payload, status,
                     attempts, available_at, lease_until, lease_token)
                VALUES (
                    'sent-test-event', 'dependency_down', 'ollama',
                    'up', 'down', '2026-11-29T11:00:00+00:00',
                    '{}', 'sending', 1,
                    '2026-11-29T11:00:00+00:00',
                    '2026-11-29T12:01:00+00:00', 'active-token'
                )
                """
            )
            conn.commit()
        finally:
            conn.close()

    def _read_event(self, db_path):
        conn = sqlite3.connect(str(db_path))
        conn.row_factory = sqlite3.Row
        try:
            return dict(
                conn.execute(
                    "SELECT * FROM notification_outbox WHERE id = 1"
                ).fetchone()
            )
        finally:
            conn.close()

    def test_mark_sent_updates_status_and_clears_lease(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            self._create_sending_event(db_path)
            sent_at = "2026-11-29T12:00:30+00:00"

            result = notification_outbox.mark_notification_sent(
                db_path, 1, "active-token", sent_at
            )

            event = self._read_event(db_path)
            self.assertTrue(result)
            self.assertEqual(event["status"], "sent")
            self.assertEqual(event["sent_at"], sent_at)
            self.assertIsNone(event["lease_until"])
            self.assertIsNone(event["lease_token"])
            self.assertIsNone(event["last_error"])

    def test_mark_sent_rejects_stale_lease_without_mutation(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            self._create_sending_event(db_path)
            before = self._read_event(db_path)

            result = notification_outbox.mark_notification_sent(
                db_path,
                1,
                "stale-token",
                "2026-11-29T12:00:30+00:00",
            )

            after = self._read_event(db_path)
            self.assertFalse(result)
            self.assertEqual(after, before)
'''

path.write_text(source.replace(needle, addition + needle))
print("NOTIFICATION_SENT_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_notification_outbox -v
