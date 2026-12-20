# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 2: Dependency Monitoring Tests
# Section: 2.1 Monitoring and History Integration
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: check the 3 dependency monitoring integration tests
# Changes: none (only a temporary test DB created)

cd /var/tmp/ai-defense-manager-shadow || exit 1
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_monitor_history_integration -v
