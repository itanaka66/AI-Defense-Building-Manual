# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.4 Routes and Authentication
# Run on: VM 230
# Script 12 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== API AUTH IMPLEMENTATION ====="
sed -n '1,220p' app/core/api_auth.py

echo
echo "===== TOKEN STORE CONFIGURATION ====="
sed -n '1,65p' app/services/api_tokens.py

echo
echo "===== AUTH TEST COVERAGE ====="
grep -R -n -E 'Authorization|Bearer|require_scope|insufficient.scope|invalid.token' \
  tests/test_security_analysis_api.py tests/test_api_auth.py 2>/dev/null \
  | head -100
