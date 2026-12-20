# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 2: Dependency Monitoring Tests
# Section: 2.3 The Monitoring CLI
# Run on: VM 230
# Script 8 of chapter 2 in this part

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
