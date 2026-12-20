# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.1 The State of Production
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify where the shadow execution verification API is implemented
# Changes: none

grep -R -n --include='*.py' -E 'execution-verifications|verify_execution|execution_verification' /var/tmp/ai-defense-manager-shadow/app
