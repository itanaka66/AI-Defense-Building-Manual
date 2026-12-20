# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 3: Tests for Reconciliation Failures
# Section: 3.2 Commit Failure
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -m pytest -q tests/test_firewall_authorization_transport.py::TestReconcileUnknownOutboxIntegration::test_commit_failure_rolls_back_registered_state
