# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 2: Tests and DB Initialization
# Section: 2.1 Outbox Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_outbox -v
