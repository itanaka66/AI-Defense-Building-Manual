# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 1: Changing the Audit Function
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change difference of the _audit helper
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py.pre-audit-principal-write /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
