# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 3: Preparing a Patch for Production
# Section: 3.3 Shadow Tests and Records
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the 2 boundary tests of the type validation
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestAuthenticatedExecutorPrincipal.test_validate_action_rejects_non_string_action_type \
  tests.test_mock_execution_adapter.MockExecutionAdapterTests.test_non_string_action_type_is_rejected_cleanly \
  -v
