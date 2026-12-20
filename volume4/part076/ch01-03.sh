# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 1: Examining the Current Design
# Section: 1.2 How Authentication Works
# Run on: VM 230
# Script 3 of chapter 1 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. EXISTING API AUTHENTICATION PATTERN ====="
sed -n '1,240p' app/api/analysis.py
echo
sed -n '1,260p' app/api/wazuh.py

echo
echo "===== 2. AUTHENTICATION DEPENDENCY ====="
sed -n '1,280p' app/core/api_auth.py

echo
echo "===== 3. API TOKEN SCOPE DEFINITIONS ====="
sed -n '1,260p' app/services/api_tokens.py

echo
echo "===== 4. ROUTER REGISTRATION CONTEXT ====="
sed -n '70,140p' app/main.py

echo
echo "===== 5. APPROVAL-RELATED CONFIGURATION ====="
grep -R -n -E 'require_scope\\(|read|analyze|admin|approve|approval' \
    app/core app/api app/services --include='*.py' | head -220

echo
echo "READ_ONLY_AUTH_INSPECTION=COMPLETE"
