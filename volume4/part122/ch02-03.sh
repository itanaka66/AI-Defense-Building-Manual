# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 2: Initializing the Execution Table
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as the ai-defense user)
# Purpose: check the effect of the execution schema initialization change on existing features
# Changes: none (shadow test run only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_gateway \
  tests.test_execution_api \
  tests.test_dry_run_api \
  tests.test_dry_run_service \
  -v
