# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 2: Querying and Settling on VM 230
# Section: 2.1 Adding the Process
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_claim_transport tests.test_firewall_claim_reconciliation tests.test_firewall_claim_outbox -v
