# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 2: A Run-Time Budget
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the worker time budget tests first
# Changes: only the shadow's test file; implementation and production unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_worker.py \
  /var/tmp/test_notification_worker.py.before_runtime_budget_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

needle = '\n\nif __name__ == "__main__":\n'
if source.count(needle) != 1:
    raise SystemExit("Expected insertion point not found uniquely")

addition = '''

    @patch.object(notification_worker.time, "monotonic", side_effect=[0, 0, 30])
    @patch.object(notification_worker, "mark_notification_sent", return_value=True)
    @patch.object(notification_worker, "send_notification")
    @patch.object(
        notification_worker,
        "claim_due_notifications",
        return_value=[{"id": 1, "lease_token": "lease-1"}],
    )
    def test_stops_claiming_when_runtime_budget_is_insufficient(
        self, claim, send, mark_sent, monotonic
    ):
        result = notification_worker.run_notification_worker(
            Path("/unused/test.db"), limit=3
        )

        self.assertEqual(result["claimed"], 1)
        self.assertEqual(result["sent"], 1)
        self.assertEqual(claim.call_count, 1)

    @patch.object(notification_worker.time, "monotonic", side_effect=[0, 70])
    @patch.object(notification_worker, "claim_due_notifications")
    def test_does_not_claim_when_initial_runtime_budget_is_insufficient(
        self, claim, monotonic
    ):
        result = notification_worker.run_notification_worker(
            Path("/unused/test.db"), limit=3
        )

        self.assertEqual(result["claimed"], 0)
        self.assertEqual(result["sent"], 0)
        claim.assert_not_called()
'''

path.write_text(source.replace(needle, addition + needle))
print("RUNTIME_BUDGET_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
