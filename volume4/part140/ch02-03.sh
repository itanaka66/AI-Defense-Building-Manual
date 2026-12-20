# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 2: The Execution Gateway
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the production execution gateway
# Changes: none (syntax check by py_compile only)

/opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/execution_gateway.py
