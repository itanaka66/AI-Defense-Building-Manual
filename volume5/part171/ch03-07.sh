# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 3: Tests for Reconciliation Failures
# Section: 3.3 All Tests
# Run on: VM 230
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -m pytest -q tests/test_firewall_authorization_outbox_state.py tests/test_firewall_authorization_transport.py
