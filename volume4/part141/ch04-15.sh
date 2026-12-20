# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.3 Placing the API
# Run on: VM 230
# Script 15 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the execution verification API to a staging file for production
# Changes: creates only /var/tmp/execution_verifications.production.py

cp -a /var/tmp/ai-defense-manager-shadow/app/api/execution_verifications.py /var/tmp/execution_verifications.production.py
