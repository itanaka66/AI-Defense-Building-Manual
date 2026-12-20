# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 3: The Verification Table Initialization
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: place the verification service verified in the shadow into production
# Changes: only 1 new file. DB and services unchanged

install -o root -g ai-defense /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py /opt/ai-defense-manager/app/services/execution_verification.py
