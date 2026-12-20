# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.1 How Connections Currently Work
# Run on: VM 230
# Script 4 of chapter 1 in this part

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
