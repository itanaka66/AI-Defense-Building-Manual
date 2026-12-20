# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.3 Placing the API
# Run on: VM 230
# Script 18 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production API placement result
# Changes: none

stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/api/execution_verifications.py && cmp /var/tmp/execution_verifications.production.py /opt/ai-defense-manager/app/api/execution_verifications.py && echo "Exact match"
