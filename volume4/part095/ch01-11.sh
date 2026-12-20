# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.4 Routes and Authentication
# Run on: VM 230
# Script 11 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== ANALYSIS ROUTE ====="
sed -n '1,130p' app/api/analysis.py

echo
echo "===== WAZUH ROUTE ====="
sed -n '1,110p' app/api/wazuh.py

echo
echo "===== AUTHENTICATION DEPENDENCIES ====="
grep -R -n -E 'def require_|Security\(|Depends\(.*token|APIKeyHeader|HTTPBearer|require_scope' \
  app | grep -v __pycache__ | head -100
