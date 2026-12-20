# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 2: Checking the Certificate and CA
# Section: 2.2 The CA That VM 230 Trusts
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== VM230: RELAY CA TRUST CONFIGURATION AUDIT ====="

cd /opt/ai-defense-manager || true

echo
echo "--- CA file resolution in relay client ---"
grep -n -B 8 -A 12 'ca_file' app/services/wazuh_relay.py

echo
echo "--- Relay TLS settings definitions ---"
grep -n -i -B 3 -A 5 'wazuh_relay' app/core/config.py

echo
echo "--- CA-related configuration names (values excluded) ---"
grep -RInE \
  'ca_file|ca_bundle|ca_cert|certificate|cert_path|ssl_context|verify=' \
  app \
  --include='*.py' \
  --exclude='*.pyc' \
  2>/dev/null | sed -E 's/(=|:)[[:space:]]*["'\''][^"'\'']*["'\'']/=\<VALUE REDACTED\>/g'

echo
echo "--- Relevant CA certificate file metadata ---"
find /etc/ssl /opt/ai-defense-manager \
  -type f \( -iname '*ca*.crt' -o -iname '*ca*.pem' -o -iname '*ca*.cer' \) \
  -printf '%p\n' 2>/dev/null | head -40

echo
echo "CA_PRIVATE_KEY_DISPLAYED=NO"
echo "BEARER_TOKEN_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
