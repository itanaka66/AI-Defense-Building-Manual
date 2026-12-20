# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 2: Investigating the 502
# Section: 2.1 State of the Indexer and the Relay
# Run on: VM 220
# Script 1 of chapter 2 in this part

echo "===== VM220: WAZUH INDEXER CONNECTIVITY DIAGNOSTICS ====="

echo
echo "--- Indexer service state ---"
systemctl is-active wazuh-indexer
systemctl show wazuh-indexer \
  -p ActiveState -p SubState -p MainPID -p Result

echo
echo "--- Local TCP listener on port 9200 ---"
ss -lntp | grep -E '127\.0\.0\.1:9200|:9200[[:space:]]' || true

echo
echo "--- Indexer recent service errors ---"
journalctl -u wazuh-indexer --since "30 minutes ago" \
  --no-pager -p err | tail -40

echo
echo "--- Relay recent service logs ---"
journalctl -u ai-defense-relay.service --since "15 minutes ago" \
  --no-pager | tail -40

echo
echo "--- Indexer CA certificate metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s' \
  /etc/credstore/ai-defense-indexer-ca

openssl x509 -in /etc/credstore/ai-defense-indexer-ca \
  -noout -subject -issuer -dates

echo
echo "INDEXER_HTTP_REQUEST=NO"
echo "CREDENTIALS_DISPLAYED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
