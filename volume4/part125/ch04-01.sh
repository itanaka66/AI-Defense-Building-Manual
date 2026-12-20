# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 4: Behavior on Failure
# Section: 4.1 Old Lease Tokens
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify that updates with the old token are rejected after the lease is re-taken
# Changes: only the shadow's tests/test_notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_stale_reclaim_test

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

needle = "    def test_claim_does_not_reclaim_unexpired_lease(self):\n"

addition = '''    def test_reclaimed_lease_rejects_all_updates_from_old_worker(self):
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
                db_path, now, lease_seconds=180
            )
            self.assertEqual(len(claimed), 1)
            new_token = claimed[0]["lease_token"]
            self.assertNotEqual(new_token, "old-token")
            before = self._read_event(db_path)

            sent = notification_outbox.mark_notification_sent(
                db_path, 1, "old-token", now
            )
            self.assertFalse(sent)

            with self.assertRaisesRegex(ValueError, "not currently claimed"):
                notification_outbox.mark_notification_failed(
                    db_path, 1, "old-token", "smtp_error", now
                )

            after = self._read_event(db_path)
            self.assertEqual(after, before)
            self.assertEqual(after["status"], "sending")
            self.assertEqual(after["lease_token"], new_token)
            self.assertEqual(after["attempts"], 2)
            self.assertEqual(
                after["lease_until"],
                "2026-11-29T12:03:00+00:00",
            )

'''

if source.count(needle) != 1:
    raise SystemExit("Expected test insertion point not found uniquely")
if "test_reclaimed_lease_rejects_all_updates_from_old_worker" in source:
    raise SystemExit("Test already exists")

path.write_text(source.replace(needle, addition + needle, 1))
print("STALE_RECLAIMED_LEASE_TEST_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox.TestNotificationOutboxClaim -v
