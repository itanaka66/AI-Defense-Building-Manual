# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.2 Tests per File
# Run on: VM 230
# Script 8 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: dependency history initialization and API integration tests
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_history tests.test_dependency_history_api -q'
