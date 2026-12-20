# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 4 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production API token management module
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/services/api_tokens.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/services/api_tokens.py /opt/ai-defense-manager/app/services/api_tokens.py.pre-shadow-rollout && echo "Backup created"
