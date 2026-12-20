# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 2: The Execution Gateway
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the production execution gateway before changing it
# Changes: creates 1 backup file. No change to production itself or the DB

cp -a /opt/ai-defense-manager/app/services/execution_gateway.py /opt/ai-defense-manager/app/services/execution_gateway.py.pre-shadow-rollout
