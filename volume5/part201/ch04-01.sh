# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 201 — Chapter 4: Tests and the Service User
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_claim_transport_cli tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration -v
