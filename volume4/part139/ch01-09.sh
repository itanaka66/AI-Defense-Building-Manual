# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.2 Tests per File
# Run on: VM 230
# Script 9 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: dependency monitoring tests including HTTPS constraints and credential loading
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_monitor tests.test_dependency_monitor_relay tests.test_dependency_monitor_history_integration tests.test_dependency_monitor_cli -q'
