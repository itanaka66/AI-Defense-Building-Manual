# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.2 Placing the Service
# Run on: VM 230
# Script 11 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the verification service to a staging file for production
# Changes: creates only /var/tmp/execution_verification_service.production.py

cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_verification_service.py /var/tmp/execution_verification_service.production.py
