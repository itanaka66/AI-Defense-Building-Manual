echo "===== VM230: LIVE WAZUH FETCH PRE-FLIGHT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- Relay client configuration ---"
grep -n -E \
  'wazuh_relay_base_url|wazuh_relay_ca_file|wazuh_relay_token_file|wazuh_relay_timeout' \
  app/core/config.py

echo
echo "--- Relay fetch limits and normalization ---"
grep -n -E \
  'limit|since_minutes|sanitize|normalize|/v1/alerts|AsyncClient' \
  app/services/wazuh_relay.py

echo
echo "--- API route behavior ---"
sed -n '1,240p' app/api/wazuh.py

echo
echo "NETWORK_REQUEST=NO"
echo "DATABASE_WRITE=NO"
echo "OLLAMA_REQUEST=NO"
echo "SOURCE_MODIFIED=NO"
