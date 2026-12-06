ROOT=/opt/ai-defense-manager

echo "===== 1. EXISTING WAZUH ANALYSIS API TESTS ====="
nl -ba "$ROOT/tests/test_security_analysis_api.py" | sed -n '1,340p'

echo
echo "===== 2. EXISTING WAZUH RELAY TESTS ====="
nl -ba "$ROOT/tests/test_wazuh_relay.py" | sed -n '1,260p'

echo
echo "===== 3. TEST FILE SUMMARY ====="
grep -nE '^[[:space:]]*(async )?def test_|^[[:space:]]*class Test' \
  "$ROOT/tests/test_security_analysis_api.py" \
  "$ROOT/tests/test_wazuh_relay.py"

echo
echo "===== INSPECTION COMPLETE ====="
