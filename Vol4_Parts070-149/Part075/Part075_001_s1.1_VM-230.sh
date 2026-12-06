ROOT=/opt/ai-defense-manager

echo "===== 1. WAZUH API IMPLEMENTATION ====="
nl -ba "$ROOT/app/api/wazuh.py" | sed -n '1,115p'

echo
echo "===== 2. ANALYSIS RESPONSE SCHEMA ====="
nl -ba "$ROOT/app/schemas/security_analysis_response.py" | sed -n '1,240p'

echo
echo "===== 3. API AUTHENTICATION DEPENDENCIES ====="
grep -nE 'require_scope|Depends|scope|verify_token' \
  "$ROOT/app/api/wazuh.py" \
  "$ROOT/app/core/api_auth.py" 2>/dev/null

echo
echo "===== INSPECTION COMPLETE ====="
