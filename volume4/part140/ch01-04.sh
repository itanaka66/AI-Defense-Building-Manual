# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 1: Deciding the Scope
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the whole shadow migration wrapper function
# Changes: none (read-only)

sed -n '163,185p' /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
