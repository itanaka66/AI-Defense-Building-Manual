# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 3: Final Check of Error Responses
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: HTTP ERROR DETAIL REVIEW ====="

echo
echo "--- analysis.py ---"
nl -ba app/api/analysis.py | sed -n '1,120p'

echo
echo "--- wazuh.py ---"
nl -ba app/api/wazuh.py | sed -n '1,140p'

echo
echo "--- api_auth.py ---"
nl -ba app/core/api_auth.py | sed -n '1,100p'

echo
echo "--- relay error definitions and handling ---"
grep -n -A8 -B5 \
  'class WazuhRelayError\|raise WazuhRelayError\|raise .*Error' \
  app/services/wazuh_relay.py

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
