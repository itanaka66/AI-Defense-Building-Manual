# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 7 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference between the production version and the verified staging version
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/services/api_tokens.py /var/tmp/api_tokens.production.py
