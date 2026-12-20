# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.3 Tests for Claiming and Completion
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before adding the send-completion tests
# Changes: only a backup file created; shadow source and tests unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_sent_tests

sha256sum \
  tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_sent_tests
