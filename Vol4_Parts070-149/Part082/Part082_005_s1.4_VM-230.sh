cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN ISSUE / REVOKE IMPLEMENTATION ====="
sed -n '1,175p' app/services/api_tokens.py

echo
echo "===== 2. CLI ISSUE / REVOKE FLOW ====="
sed -n '125,195p' app/cli/api_tokens.py

echo
echo "===== 3. AUDIT LOG TABLE DEFINITION ====="
sed -n '55,90p' app/services/analysis_history.py

echo
echo "===== 4. AUDIT WRITER TRANSACTION PATTERN ====="
sed -n '150,190p' app/services/execution_gateway.py
sed -n '250,290p' app/services/analysis_history.py
