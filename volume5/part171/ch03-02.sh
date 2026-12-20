# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 3: Tests for Reconciliation Failures
# Section: 3.1 lookup Failure
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -m pytest -q tests/test_firewall_authorization_transport.py::TestReconcileUnknownOutboxIntegration::test_lookup_failure_keeps_database_state_unknown
