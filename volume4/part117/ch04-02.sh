# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 4: Differences Between Production and the Shadow
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production/shadow diff of the API token management service
# Changes: none (read-only)

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

diff -u \
  "$PROD/app/services/api_tokens.py" \
  "$SHADOW/app/services/api_tokens.py"
