# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production/shadow diff of the API token management service
# Changes: none (read-only)

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

diff -u \
  "$PROD/app/services/api_tokens.py" \
  "$SHADOW/app/services/api_tokens.py"
