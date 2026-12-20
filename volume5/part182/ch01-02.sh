# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 182 — Chapter 1: Checking the Signature Format
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorization_signer -v
