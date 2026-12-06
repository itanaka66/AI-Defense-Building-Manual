cd /opt/ai-defense-manager || exit 1

echo "===== MAIN IMPORTS AND APP SETUP ====="
sed -n '1,135p' app/main.py

echo
echo "===== EXISTING ASYNC SERVICE TEST STYLE ====="
sed -n '1,115p' tests/test_log_analysis_agent.py

echo
echo "===== EXISTING API TEST STYLE ====="
sed -n '1,115p' tests/test_wazuh_api_edges.py

echo
echo "===== HTTPX VERSION ====="
./venv/bin/python -c 'import httpx; print(httpx.__version__)'

echo
echo "===== MONITOR IMPLEMENTATION PRECHECK COMPLETE ====="
