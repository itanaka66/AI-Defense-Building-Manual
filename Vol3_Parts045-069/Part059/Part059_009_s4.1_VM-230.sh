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
