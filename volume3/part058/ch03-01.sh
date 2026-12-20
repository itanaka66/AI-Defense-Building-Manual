# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 3: Checking Scope Types
# Section: 3.1 The Current Check
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN SCOPE VALIDATION SOURCE AUDIT ====="

echo
echo "--- 1. verify_token implementation ---"
grep -n -A100 -B10 '^def verify_token' app/services/api_tokens.py

echo
echo "--- 2. Scope parsing and validation references ---"
grep -n -E 'json.loads|ALLOWED_SCOPES|scopes|compare_digest|PermissionError' app/services/api_tokens.py

echo
echo "--- 3. Token table schema initialization ---"
grep -n -A35 -B5 'CREATE TABLE' app/services/api_tokens.py

echo
echo "--- 4. Current source hash ---"
sha256sum app/services/api_tokens.py app/cli/api_tokens.py

echo
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "PRODUCTION_TOKEN_STORE_MODIFIED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
