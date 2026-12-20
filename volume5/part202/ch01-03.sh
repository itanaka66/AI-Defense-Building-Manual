# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 202 — Chapter 1: Failure Judgment in the Authorization Command
# Section: 1.1 Tests
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest -v tests.test_firewall_authorization_transport_cli tests.test_firewall_claim_transport_cli
