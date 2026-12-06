# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the shadow CLI displays TOKEN_ID
# Changes: none

grep -n -C 3 'TOKEN_ID' /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
