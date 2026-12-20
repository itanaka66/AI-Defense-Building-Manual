# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 3: Final Check of Error Responses
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API ERROR DISCLOSURE FINAL AUDIT ====="

echo
echo "--- 1. HTTP error response declarations ---"
grep -RInE \
  'HTTPException|JSONResponse|PlainTextResponse|Response\(' \
  app --include='*.py' || true

echo
echo "--- 2. Exception disclosure patterns ---"
grep -RInE \
  'str\(e\)|str\(exc\)|repr\(e\)|repr\(exc\)|traceback|format_exc|exc_info|debug=True|reload=True' \
  app --include='*.py' || true

echo
echo "--- 3. Logging and print statements ---"
grep -RInE \
  'logger\.(debug|info|warning|error|exception)|logging\.|print\(' \
  app --include='*.py' || true

echo
echo "--- 4. Token exposure patterns ---"
grep -RInE \
  'Authorization|access_token|secret_hash|token_value|api_token|Bearer' \
  app --include='*.py' || true

echo
echo "--- 5. Service runtime ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result \
  --no-pager

echo
echo "READ_ONLY_AUDIT=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
