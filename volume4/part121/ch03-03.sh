# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 3: Initializing the Execution Verification Table
# Section: 3.1 Fixing It
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests as the ai-defense service user)
# Purpose: re-verify execution verification initialization and related tests
# Changes: none (test DB only; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_verification_service \
  tests.test_execution_verification_api -v
