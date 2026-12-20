# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.1 Listening and the DB Location
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== ANALYSIS HISTORY DB CONNECTION ====="
sed -n '1,180p' app/services/analysis_history.py

echo
echo "===== API TOKEN STORE ====="
sed -n '1,160p' app/services/api_tokens.py

echo
echo "===== ALL DB_PATH REFERENCES ====="
grep -RInE 'DB_PATH|ai-defense\.db|sqlite3\.connect' app \
  --include='*.py' 2>/dev/null

echo
echo "===== EXTERNAL INTEGRATION CONFIGURATION REFERENCES ====="
grep -RInE 'WAZUH|SMTP|WEBHOOK|NOTIFICATION|OLLAMA|API_KEY|TOKEN' \
  app/core app/services app/agents \
  --include='*.py' 2>/dev/null | head -100
