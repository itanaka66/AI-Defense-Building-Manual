# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.1 Tests for Failure Handling
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add failure, retry and old lease token tests for notification_outbox
# Changes: only the shadow's tests/test_notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_failure_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

needle = '\n\nif __name__ == "__main__":\n'
if source.count(needle) != 1:
    raise SystemExit("Expected test insertion point was not found uniquely")

addition = '''

class TestNotificationOutboxFailure(unittest.TestCase):
    def _create_claimed_event(self, db_path, now, attempts=1):
        notification_outbox.initialize_notification_outbox(db_path)

        conn = sqlite3.connect(str(db_path))
        try:
            conn.execute(
                """
                INSERT INTO notification_outbox
                    (event_key, event_type, dependency, previous_status,
                     current_status, occurred_at, payload, status,
                     attempts, available_at, lease_until, lease_token)
                VALUES (?, 'dependency_down', 'ollama', 'up', 'down',
                        ?, '{}', 'sending', ?, ?, ?, ?)
                """,
                (
                    "ollama:up:down:" + now,
                    now,
                    attempts,
                    now,
                    "lease-current",
                    "lease-current",
                ),
            )
            conn.commit()
        finally:
            conn.close()

    def _read_event(self, db_path):
        conn = sqlite3.connect(str(db_path))
        conn.row_factory = sqlite3.Row
        try:
            row = conn.execute(
                "SELECT * FROM notification_outbox WHERE id = 1"
            ).fetchone()
            return dict(row)
        finally:
            conn.close()

    def test_failure_schedules_retry_and_clears_lease(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_claimed_event(db_path, now)

            result = notification_outbox.mark_notification_failed(
                db_path,
                1,
                "lease-current",
                "smtp_unavailable",
                now,
                max_attempts=5,
                base_delay_seconds=30,
            )

            event = self._read_event(db_path)
            self.assertEqual(result, "pending")
            self.assertEqual(event["status"], "pending")
            self.assertEqual(
                event["available_at"],
                "2026-11-29T12:00:30+00:00",
            )
            self.assertIsNone(event["lease_until"])
            self.assertIsNone(event["lease_token"])
            self.assertEqual(event["last_error"], "smtp_unavailable")

    def test_failure_moves_to_dead_letter_at_attempt_limit(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_claimed_event(db_path, now, attempts=5)

            result = notification_outbox.mark_notification_failed(
                db_path,
                1,
                "lease-current",
                "smtp_unavailable",
                now,
                max_attempts=5,
                base_delay_seconds=30,
            )

            event = self._read_event(db_path)
            self.assertEqual(result, "dead_letter")
            self.assertEqual(event["status"], "dead_letter")
            self.assertEqual(event["available_at"], now)
            self.assertIsNone(event["lease_token"])

    def test_failure_rejects_stale_lease_token_without_mutation(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_claimed_event(db_path, now)

            before = self._read_event(db_path)
            with self.assertRaisesRegex(
                ValueError,
                "not currently claimed",
            ):
                notification_outbox.mark_notification_failed(
                    db_path,
                    1,
                    "lease-stale",
                    "smtp_unavailable",
                    now,
                )

            after = self._read_event(db_path)
            self.assertEqual(after, before)
'''

path.write_text(source.replace(needle, addition + needle))
print("NOTIFICATION_FAILURE_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_notification_outbox -v
