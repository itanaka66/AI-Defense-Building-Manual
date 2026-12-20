# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.2 Tests per File
# Run on: VM 230
# Script 10 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the existing tests related to the main.py changes
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_request_body_limit tests.test_config tests.test_readiness tests.test_execution_api tests.test_execution_verification_api tests.test_dry_run_api -q'
