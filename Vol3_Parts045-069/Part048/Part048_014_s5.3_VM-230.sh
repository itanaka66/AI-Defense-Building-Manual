echo "===== WAZUH RELAY INPUT SHAPE AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- fetch_wazuh_events implementation ---"
nl -ba app/services/wazuh_relay.py | sed -n '88,230p'

echo
echo "--- Wazuh API response extraction and conversion call sites ---"
grep -R -n -E 'affected_items|_convert_alert|fetch_wazuh_events|rule\.groups|rule\.level' \
  app --include='*.py' \
  --exclude-dir='__pycache__'

echo
echo "--- Relay configuration field names only ---"
grep -n -E 'wazuh_relay|wazuh_api' app/core/config.py

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
