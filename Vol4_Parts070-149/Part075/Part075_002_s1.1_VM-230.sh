ROOT=/opt/ai-defense-manager

echo "===== 1. WAZUH REQUEST SCHEMA ====="
nl -ba "$ROOT/app/schemas/wazuh.py" | sed -n '1,200p'

echo
echo "===== 2. API AUTHENTICATION IMPLEMENTATION ====="
nl -ba "$ROOT/app/core/api_auth.py" | sed -n '1,120p'

echo
echo "===== 3. EXISTING WAZUH API TESTS ====="
find "$ROOT/tests" -maxdepth 1 -type f \
  -iname '*wazuh*' -printf '%f\n' | sort

echo
echo "===== 4. EXISTING API TEST COVERAGE ====="
grep -RniE \
  'get_wazuh_events|analyze_wazuh_events|/api/v1/wazuh|WazuhAnalysisRequest' \
  "$ROOT/tests" --include='test_*.py' || true

echo
echo "===== INSPECTION COMPLETE ====="
