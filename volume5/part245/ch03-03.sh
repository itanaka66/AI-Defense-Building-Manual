# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 3: Checking the Separation
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_claim_transport_cli tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration -v
