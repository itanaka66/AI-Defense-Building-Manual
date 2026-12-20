# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 2: Tests and DB Initialization
# Section: 2.2 Adding It to DB Initialization
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox tests.test_execution_gateway tests.test_execution_authorization_claim -v
