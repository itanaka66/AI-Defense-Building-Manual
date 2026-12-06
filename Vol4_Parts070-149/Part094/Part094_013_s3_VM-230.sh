cd /opt/ai-defense-manager

echo "===== HTTP TEST FIXTURES ====="
sed -n '175,310p' tests/test_security_analysis_api.py

echo
echo "===== SECURITY REPORT SCHEMA ====="
sed -n '1,180p' app/schemas/security_report.py

echo
echo "===== HTTP TEST IMPORTS ====="
sed -n '1,35p' tests/test_security_analysis_api.py
