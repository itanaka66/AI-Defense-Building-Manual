# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 3: Checking on the Shadow DB
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: rerun all tests of the shadow execution verification service
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_service -v
