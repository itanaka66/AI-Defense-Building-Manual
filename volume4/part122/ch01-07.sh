# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.3 A Test for Failure Partway
# Run on: VM 230
# Script 7 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of the execution gateway, verification and analysis history tests
# Changes: none (test run only; no change to production)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_gateway \
  tests.test_execution_verification_service \
  tests.test_execution_verification_api \
  -v
