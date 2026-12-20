# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 4: Duplicates in the Notification Worker Tests
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the notification worker tests before fixing them
# Changes: creates 1 backup file in the shadow. The original file is not changed

test ! -e /var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py.pre-remove-duplicates && cp -a /var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py /var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py.pre-remove-duplicates && echo "Backup created"
