# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 2: The Dependency History API
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: regression tests of the 3 dependency history files
# Changes: only a temporary test DB and temporary files

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s /var/tmp/ai-defense-manager-shadow/tests -p 'test_dependency_history.py' -v
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s /var/tmp/ai-defense-manager-shadow/tests -p 'test_dependency_monitor_history_integration.py' -v
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s /var/tmp/ai-defense-manager-shadow/tests -p 'test_dependency_history_api.py' -v
