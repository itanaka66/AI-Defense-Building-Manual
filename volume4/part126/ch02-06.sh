# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 2: Undoing Notification Claims
# Section: 2.2 Checking the Update Count
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of all notification Outbox / worker tests
# Changes: test run only; production unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_worker
