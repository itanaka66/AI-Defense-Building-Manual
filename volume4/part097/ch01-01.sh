# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 97 — Chapter 1: Checking How Tokens Work
# Run on: VM 230
# Script 1 of chapter 1 in this part

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== API TOKEN IMPLEMENTATION ====="
sed -n '1,280p' "$SHADOW/app/services/api_tokens.py"

echo
echo "===== AUTHENTICATION IMPLEMENTATION ====="
sed -n '1,260p' "$SHADOW/app/core/api_auth.py"

echo
echo "===== TOKEN MANAGEMENT ROUTES ====="
grep -R -n -E \
  'create_api_token|issue_api_token|revoke_api_token|api.tokens|token' \
  "$SHADOW/app/api" "$SHADOW/app/cli" | head -100

echo
echo "===== TOKEN TEST HELPERS ====="
grep -R -n -E \
  'create_api_token|token_hash|Authorization.*Bearer|Bearer ' \
  /opt/ai-defense-manager/tests | head -100
