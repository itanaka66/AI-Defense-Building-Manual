# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 2: A Run-Time Budget
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: mock the external processing in the initial insufficient-time test
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

old = '''    @patch("time.monotonic", side_effect=[0, 70])
    @patch.object(notification_worker, "claim_due_notifications")
    def test_does_not_claim_when_initial_runtime_budget_is_insufficient(
        self, claim, monotonic
    ):
'''

new = '''    @patch("time.monotonic", side_effect=[0, 70])
    @patch.object(notification_worker, "mark_notification_sent", return_value=True)
    @patch.object(notification_worker, "send_notification")
    @patch.object(
        notification_worker,
        "claim_due_notifications",
        return_value=[{"id": 1, "lease_token": "lease-1"}],
    )
    def test_does_not_claim_when_initial_runtime_budget_is_insufficient(
        self, claim, send, mark_sent, monotonic
    ):
'''

if source.count(old) != 1:
    raise SystemExit("Expected test definition was not found uniquely")

path.write_text(source.replace(old, new))
print("INITIAL_BUDGET_TEST_MOCKS_FIXED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
