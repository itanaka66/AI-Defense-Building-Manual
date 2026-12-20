# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 4: Checking Authentication in Production
# Section: 4.4 Does Information Leak?
# Run on: VM 230
# Script 5 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API AUTH SECURITY AUDIT ====="

echo
echo "--- 1. Authentication implementation ---"
sed -n '1,240p' app/core/api_auth.py

echo
echo "--- 2. Token verification and lifecycle ---"
grep -nE -B 5 -A 12 \
  'def verify_token|def revoke_token|def issue_token|last_used_at|expires_at|revoked_at|compare_digest|logger|print\(' \
  app/services/api_tokens.py

echo
echo "--- 3. Potential token logging ---"
grep -R -nE \
  'Authorization|Bearer|access_token|secret_hash|TOKEN_VALUE|logger\.(debug|info|warning|error|exception)|print\(' \
  app/core app/api app/services \
  --include='*.py' |
grep -v 'secret_hash = hashlib.sha256' |
head -100

echo
echo "--- 4. Exception response handling ---"
grep -R -nE \
  'exception_handler|HTTPException|traceback|debug=True|detail=|raise .* from' \
  app/main.py app/api \
  --include='*.py' |
head -120

echo
echo "--- 5. Service logging configuration ---"
systemctl show ai-defense-manager.service \
  -p StandardOutput -p StandardError -p LogLevelMax

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
