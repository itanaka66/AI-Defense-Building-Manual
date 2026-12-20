# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 4: Checking Authentication in Production
# Section: 4.1 Input Shape of the Analysis API
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ANALYSIS REQUEST SCHEMA INSPECTION ====="

echo
echo "--- Request schema ---"
sed -n '1,240p' app/schemas/analysis.py

echo
echo "--- Related nested schemas ---"
grep -R -nE 'class AIAnalysisRequest|class .*Request|Field\(' app/schemas

echo
echo "SOURCE_MODIFIED=NO"
echo "AUTH_REQUESTS_SENT=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
