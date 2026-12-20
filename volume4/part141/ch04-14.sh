# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.2 Placing the Service
# Run on: VM 230
# Script 14 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production placement result
# Changes: none

stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/services/execution_verification_service.py && cmp /var/tmp/execution_verification_service.production.py /opt/ai-defense-manager/app/services/execution_verification_service.py && echo "Exact match"
