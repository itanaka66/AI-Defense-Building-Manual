# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 3: Tests for Mismatched Authorizations
# Run on: VM 230
# Script 6 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorization_signer -v
