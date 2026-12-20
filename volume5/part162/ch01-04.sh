# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 1: Separating the Error Types
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m unittest tests.test_firewall_authorization_signer tests.test_execution_authorization_claim tests.test_execution_gateway -v
