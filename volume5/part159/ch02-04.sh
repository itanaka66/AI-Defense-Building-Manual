# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 2: The Claiming Function
# Section: 2.2 Validating the Approval ID and the Block Content
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/execution_gateway.py && grep -n '^def claim_execution_for_authorization' app/services/execution_gateway.py
