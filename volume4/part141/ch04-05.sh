# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.1 The State of Production
# Run on: VM 230
# Script 5 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check API router imports and registration
# Changes: none

grep -n -E 'execution|include_router|from app.api' /opt/ai-defense-manager/app/main.py
