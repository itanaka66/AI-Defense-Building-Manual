# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.1 The State of Production
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify the execution verification API file name
# Changes: none

find /opt/ai-defense-manager/app/api -maxdepth 1 -type f -name '*.py' -printf '%f\n' | sort
