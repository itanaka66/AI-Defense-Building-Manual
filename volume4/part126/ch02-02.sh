# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 2: Undoing Notification Claims
# Section: 2.1 On Failure Partway
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the added claim rollback test alone
# Changes: test run only; production unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 -m py_compile tests/test_notification_outbox.py || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox.TestNotificationOutboxClaim.test_claim_rolls_back_all_updates_when_one_update_fails
