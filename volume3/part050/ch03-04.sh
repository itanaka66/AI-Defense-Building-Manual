# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 3: Fixing the Address the Relay Allows
# Section: 3.4 Checking the Listening Port
# Run on: VM 220
# Script 4 of chapter 3 in this part

echo "===== VM220: RELAY POST-RESTART LISTENER VERIFICATION ====="

echo
echo "--- Wait briefly for service initialization ---"
sleep 3

echo
echo "--- Service state and process ---"
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p MainPID -p ActiveState -p SubState

echo
echo "--- TCP listener ---"
ss -lntp '( sport = :8765 )'

echo
echo "--- Recent service journal ---"
journalctl -u ai-defense-relay.service -n 20 --no-pager

echo
echo "--- Authorized client setting ---"
grep -n '^ALLOWED_CLIENT' /opt/ai-defense-relay/relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "VM230_API_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
