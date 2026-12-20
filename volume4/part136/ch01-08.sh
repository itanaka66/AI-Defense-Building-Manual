# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 1: Changing the Audit Function
# Run on: VM 230
# Script 8 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check principal passing in all audit calls
# Changes: none

grep -n -A 2 '_audit(' /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
