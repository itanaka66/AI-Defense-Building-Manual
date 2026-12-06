# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the result of removing the TOKEN_ID display
# Changes: none

grep -n -C 2 -E 'TOKEN_ID|TOKEN_ISSUED|NAME=|PRINCIPAL_ID' /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
