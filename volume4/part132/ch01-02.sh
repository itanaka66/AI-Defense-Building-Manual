# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 1: Inventory of API Authentication
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: list all API endpoint definitions and HTTP methods
# Changes: none

grep -n -E -e '@router\.' -e '^async def ' -e '^def ' /var/tmp/ai-defense-manager-shadow/app/api/*.py
