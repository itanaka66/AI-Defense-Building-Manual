# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 3: Notification Registration and Rollback
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: verify the enqueue rollback behavior alone
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox.TestNotificationOutbox.test_enqueue_respects_caller_rollback \
  -v
