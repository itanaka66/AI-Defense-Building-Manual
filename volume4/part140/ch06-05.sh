# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 6: Authentication
# Run on: VM 230
# Script 5 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the API authentication module
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py /var/tmp/api_auth.production.py
