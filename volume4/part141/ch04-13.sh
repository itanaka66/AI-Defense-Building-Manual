# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.2 Placing the Service
# Run on: VM 230
# Script 13 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: place the execution verification service in production
# Changes: 1 new file, owner root:ai-defense, mode 640

install -o root -g ai-defense -m 640 /var/tmp/execution_verification_service.production.py /opt/ai-defense-manager/app/services/execution_verification_service.py
