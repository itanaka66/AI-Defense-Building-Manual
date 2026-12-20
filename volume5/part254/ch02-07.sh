# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 2: Tests
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_claim_gate_e2e
