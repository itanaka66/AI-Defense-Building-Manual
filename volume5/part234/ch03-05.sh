# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 3: Stopping Sending Safely
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration tests.test_firewall_claim_reconciliation tests.test_firewall_claim_transport_cli tests.test_firewall_claim_gate_e2e
