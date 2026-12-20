# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.3 Tests for Claiming and Completion
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add tests for notification claiming, lease re-taking and keeping unexpired leases
# Changes: only the shadow's tests/test_notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_claim_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

needle = '\n\nif __name__ == "__main__":\n'
if source.count(needle) != 1:
    raise SystemExit("Expected test insertion point was not found uniquely")

addition = '''

class TestNotificationOutboxClaim(unittest.TestCase):
    def _create_event(
        self,
        db_path,
        *,
        status="pending",
        attempts=0,
        available_at="2026-11-29T12:00:00+00:00",
        lease_until=None,
        lease_token=None,
    ):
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
                        ?, '{}', ?, ?, ?, ?, ?)
                """,
                (
                    "event-" + status + "-" + str(attempts),
                    "2026-11-29T11:00:00+00:00",
                    status,
                    attempts,
                    available_at,
                    lease_until,
                    lease_token,
                ),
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

    def test_claim_pending_event_assigns_lease_and_increments_attempts(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_event(db_path)

            claimed = notification_outbox.claim_due_notifications(
                db_path,
                now,
                lease_seconds=60,
            )

            self.assertEqual(len(claimed), 1)
            self.assertEqual(claimed[0]["status"], "sending")
            self.assertEqual(claimed[0]["attempts"], 1)
            self.assertEqual(
                claimed[0]["lease_until"],
                "2026-11-29T12:01:00+00:00",
            )
            self.assertTrue(claimed[0]["lease_token"])

    def test_claim_reclaims_expired_lease_with_new_token(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_event(
                db_path,
                status="sending",
                attempts=1,
                lease_until="2026-11-29T11:59:00+00:00",
                lease_token="old-token",
            )

            claimed = notification_outbox.claim_due_notifications(
                db_path,
                now,
                lease_seconds=60,
            )

            self.assertEqual(len(claimed), 1)
            self.assertEqual(claimed[0]["attempts"], 2)
            self.assertNotEqual(claimed[0]["lease_token"], "old-token")
            self.assertEqual(claimed[0]["lease_until"],
                             "2026-11-29T12:01:00+00:00")

    def test_claim_does_not_reclaim_unexpired_lease(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "outbox.db"
            now = "2026-11-29T12:00:00+00:00"
            self._create_event(
                db_path,
                status="sending",
                attempts=1,
                lease_until="2026-11-29T12:01:00+00:00",
                lease_token="active-token",
            )

            claimed = notification_outbox.claim_due_notifications(
                db_path,
                now,
                lease_seconds=60,
            )

            self.assertEqual(claimed, [])
            event = self._read_event(db_path)
            self.assertEqual(event["lease_token"], "active-token")
            self.assertEqual(event["attempts"], 1)
'''

path.write_text(source.replace(needle, addition + needle))
print("NOTIFICATION_CLAIM_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_notification_outbox -v
