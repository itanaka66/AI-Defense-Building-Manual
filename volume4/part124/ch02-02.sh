# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.2 Serializing the Check and the Update
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before fixing notification failure handling
# Changes: only a backup file created; shadow source and tests unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/notification_outbox.py \
  /var/tmp/notification_outbox.py.before_failure_atomicity

cp -a tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_failure_atomicity

sha256sum \
  app/services/notification_outbox.py \
  tests/test_notification_outbox.py \
  /var/tmp/notification_outbox.py.before_failure_atomicity \
  /var/tmp/test_notification_outbox.py.before_failure_atomicity
