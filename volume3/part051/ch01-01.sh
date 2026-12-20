# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 1: Connection Settings and the HTTPS Implementation
# Section: 1.1 VM 230's Connection Target
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: WAZUH RELAY CONNECTION CONFIGURATION AUDIT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- Relay configuration references (secrets excluded) ---"
grep -RInE \
  '192\.168\.0\.220|8765|WAZUH.*(URL|HOST|PORT)|RELAY.*(URL|HOST|PORT)' \
  app \
  --include='*.py' \
  --exclude='*.pyc' \
  2>/dev/null

echo
echo "--- Relay service implementation: connection and auth structure ---"
grep -n -C 4 -E \
  'urlopen|Request\(|Authorization|Bearer|timeout|https?://' \
  app/services/wazuh_relay.py

echo
echo "--- VM230 process and service state ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p User -p WorkingDirectory

echo
echo "--- Network route to VM220 ---"
ip route get 192.168.0.220

echo
echo "CONFIGURATION_CHANGED=NO"
echo "HTTP_REQUEST=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "OLLAMA_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
echo "SECRETS_DISPLAYED=NO"
