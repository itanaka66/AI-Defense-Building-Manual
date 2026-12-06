# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: check the dependency monitoring, CLI, history and notification Outbox tests together
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_monitor_history_integration \
  tests.test_notification_outbox_integration -v
