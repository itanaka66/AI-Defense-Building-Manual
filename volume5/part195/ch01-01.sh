# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 195 — Chapter 1: Testing in the Virtual Environment
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_authorizations_api tests.test_firewall_claim_outbox
