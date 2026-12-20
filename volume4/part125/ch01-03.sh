# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 1: Tests for the Worker and the CLI
# Section: 1.1 The Worker's Basic Paths
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the current behavior that an exception propagates on a DB record error after SMTP failure
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_worker.py \
  /var/tmp/test_notification_worker.py.before_failure_record_test

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

needle = '\n\nif __name__ == "__main__":\n'
if source.count(needle) != 1:
    raise SystemExit("Expected test insertion point was not found uniquely")

addition = '''

    @patch.object(
        notification_worker,
        "mark_notification_failed",
        side_effect=OSError("simulated database failure"),
    )
    @patch.object(
        notification_worker,
        "send_notification",
        side_effect=OSError("simulated SMTP failure"),
    )
    @patch.object(
        notification_worker,
        "claim_due_notifications",
        return_value=[{"id": 1, "lease_token": "lease-1"}],
    )
    def test_failure_record_database_error_propagates(
        self, claim, send, mark_failed
    ):
        with self.assertRaisesRegex(OSError, "simulated database failure"):
            notification_worker.run_notification_worker(
                Path("/unused/test.db"), limit=1
            )
        mark_failed.assert_called_once()
'''

path.write_text(source.replace(needle, addition + needle))
print("WORKER_FAILURE_RECORD_ERROR_TEST_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
