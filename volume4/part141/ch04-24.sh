# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.4 Registering the Router
# Run on: VM 230
# Script 24 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check imports and router registration for duplicates and placement
# Changes: none

grep -n -E 'execution_verifications_router|execution_verifications import' /opt/ai-defense-manager/app/main.py
