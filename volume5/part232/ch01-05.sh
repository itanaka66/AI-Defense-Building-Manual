# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 1: Rolling Back Registration Together
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest tests.test_firewall_authorization_outbox tests.test_firewall_authorization_outbox_state tests.test_firewall_claim_outbox tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration -v
