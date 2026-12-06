# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of all notification Outbox / worker tests
# Changes: test run only; production unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_worker
