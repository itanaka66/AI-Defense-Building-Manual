cd /opt/ai-defense-manager

echo "===== WAZUH EDGE TESTS ====="
sed -n '1,320p' tests/test_wazuh_api_edges.py

echo
echo "===== RESPONSE CONSTRUCTION TESTS ====="
grep -RIn "from_result\\|SecurityAnalysisResult(" tests --include='*.py'

echo
echo "===== SANITIZER TESTS ====="
grep -RIn "sanitize_analysis_text" tests --include='*.py'

echo
echo "===== TEST CONFIGURATION ====="
ls -l pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null
