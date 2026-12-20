# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 1: Notification Outbox Integration Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: check the 3 Outbox integration tests
# Changes: none (only a temporary test DB created)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox_integration -v
