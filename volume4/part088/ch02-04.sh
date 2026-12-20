# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 2: Building the Outbox
# Section: 2.3 The Full Test Suite
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY / OUTBOX REGRESSION ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_history \
  tests.test_dependency_monitor_history_integration \
  tests.test_dependency_monitor \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_monitor_api \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v

echo
echo "===== FULL UNIT TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1 \
  | tail -60
