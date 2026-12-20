# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.3 Testing Authentication over HTTP
# Run on: VM 230
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: WAZUH ANALYZE ROUTE SOURCE INSPECTION ====="

echo
echo "--- 1. Wazuh API route ---"
nl -ba app/api/wazuh.py | sed -n '1,240p'

echo
echo "--- 2. AI analysis service ---"
nl -ba app/services/ai_analysis.py | sed -n '1,280p'

echo
echo "--- 3. Analysis request schema ---"
grep -R -n -A45 -B5 \
  "class.*Analysis\|events:" \
  app/schemas

echo
echo "--- 4. Wazuh analysis call references ---"
grep -R -n \
  "analyze_wazuh_events\|analyze_events\|get_wazuh_events" \
  app --include='*.py'

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "API_REQUESTS_SENT=NO"
echo "EXTERNAL_NETWORK_REQUESTS=NO"
echo "PRODUCTION_DATABASE_CHANGED=NO"
