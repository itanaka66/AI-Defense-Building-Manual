# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 2: Tests
# Section: 2.2 Integration Tests
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest -v tests.test_firewall_authorization_transport tests.test_firewall_authorization_outbox tests.test_firewall_authorization_signer tests.test_firewall_authorization_transport_integration
