# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of all Outbox tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox -v
