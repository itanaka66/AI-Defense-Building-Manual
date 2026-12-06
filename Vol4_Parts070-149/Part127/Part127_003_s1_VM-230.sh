# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the dependency history, Outbox and integration tests
# Changes: none (only a temporary test DB created)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_history \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
