# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 3: Recovery and Expiry
# Section: 3.1 resolve_execution_recovery()
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-run the transaction protection tests for recovery
# Changes: none (shadow test run only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionRecoveryResolution.test_recovery_resolution_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionRecoveryResolution.test_recovery_resolution_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
