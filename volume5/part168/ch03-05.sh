# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 3: Fixing the Sending Process
# Section: 3.2 Integration Tests
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_authorization_outbox_migration tests.test_firewall_authorization_signer tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorizations_api
