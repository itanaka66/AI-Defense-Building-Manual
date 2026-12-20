# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.3 Notification-Related Tests
# Run on: VM 230
# Script 9 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== AVAILABLE NOTIFICATION TEST FILES ====="
find tests -maxdepth 1 -type f -name 'test_*notification*.py' -printf '%f\n' | sort

echo
echo "===== NOTIFICATION TEST DISCOVERY ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*notification*.py' -v

echo
echo "===== DEPENDENCY MONITOR TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_monitor_history_integration
