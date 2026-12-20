# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 3: Confirming That the Report Is in the HTTP Response
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== HTTP TEST FIXTURES ====="
sed -n '175,310p' tests/test_security_analysis_api.py

echo
echo "===== SECURITY REPORT SCHEMA ====="
sed -n '1,180p' app/schemas/security_report.py

echo
echo "===== HTTP TEST IMPORTS ====="
sed -n '1,35p' tests/test_security_analysis_api.py
