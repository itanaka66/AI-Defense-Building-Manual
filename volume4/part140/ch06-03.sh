# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 6: Authentication
# Run on: VM 230
# Script 3 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the API authentication module between production and the shadow
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/core/api_auth.py /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py
