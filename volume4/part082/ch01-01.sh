# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 1: Keeping Issuance and Revocation in the Audit Log
# Section: 1.1 Current Token Management
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN SERVICE ====="
sed -n '1,320p' app/services/api_tokens.py

echo
echo "===== 2. TOKEN AUTHENTICATION ====="
sed -n '1,320p' app/core/api_auth.py

echo
echo "===== 3. TOKEN CLI ====="
sed -n '1,320p' app/cli/api_tokens.py

echo
echo "===== 4. TOKEN API ROUTES ====="
find app/api -maxdepth 1 -type f -name '*token*' -print

echo
echo "===== 5. TOKEN AUDIT TESTS ====="
grep -R -nE 'issue|revoke|secret|token_hash|expires|audit|recovery' \
  tests/test_api_tokens.py tests/test_token* 2>/dev/null | head -240

echo
echo "===== 6. TOKEN SERVICE REFERENCES ====="
grep -R -nE 'issue_api_token|revoke_api_token|initialize_api_token_store|ALLOWED_SCOPES' \
  app --include='*.py'
