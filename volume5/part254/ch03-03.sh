# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 3: The Command
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_authorization_transport tests.test_firewall_authorization_transport_integration tests.test_firewall_authorization_transport_cli tests.test_firewall_claim_gate_e2e
