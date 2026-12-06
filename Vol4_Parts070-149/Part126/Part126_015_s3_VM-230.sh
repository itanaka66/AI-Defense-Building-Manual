# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: combined regression check of the Outbox and the notification worker
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_worker -v
