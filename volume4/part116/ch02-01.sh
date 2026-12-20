# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 2: The Execution Verification Table
# Section: 2.1 Triggers and Existing Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all tests of the verification service
# Changes: none (in-memory test DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
