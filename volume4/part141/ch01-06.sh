# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the recovery API
# Changes: generates a pyc file on the staging side

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/recovery.production.py
