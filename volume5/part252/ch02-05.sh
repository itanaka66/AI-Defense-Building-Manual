# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 2: SSH Profiles for Claim Sending
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_claim_transport_cli tests.test_firewall_claim_transport tests.test_firewall_claim_transport_integration tests.test_firewall_inspect_worker -v
