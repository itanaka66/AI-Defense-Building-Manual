# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 182 — Chapter 2: Rejection Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorization_signer -v
