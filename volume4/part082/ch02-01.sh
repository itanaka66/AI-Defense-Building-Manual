# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 2: A Final Review of the Token Mechanism
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN SERVICE ====="
sed -n '1,300p' app/services/api_tokens.py

echo
echo "===== 2. TOKEN CLI ====="
sed -n '1,300p' app/cli/api_tokens.py

echo
echo "===== 3. API AUTHORIZATION ====="
sed -n '1,220p' app/core/api_auth.py

echo
echo "===== 4. TOKEN-RELATED ROUTE SCOPE CHECK ====="
grep -RInE 'require_scope|verify_token|issue_token|revoke_token|list_tokens' app \
  --include='*.py' \
  --exclude='api_tokens.py' \
  --exclude='api_auth.py' \
  --exclude='*.pyc'

echo
echo "===== 5. FILE PERMISSIONS ====="
stat -c '%A %a %U:%G %n' \
  app/services/api_tokens.py \
  app/cli/api_tokens.py \
  app/core/api_auth.py

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
