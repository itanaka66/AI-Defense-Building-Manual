# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 2: Independent Verification
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: run the execution verification service unit tests
# Changes: none (test runs only)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_service -v'
