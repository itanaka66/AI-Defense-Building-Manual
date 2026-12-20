# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 210 — Chapter 3: Fixing the Gate
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_execution_claim_gate tests.test_firewall_claim_gate_e2e tests.test_firewall_authorization_transport tests.test_firewall_claim_transport
