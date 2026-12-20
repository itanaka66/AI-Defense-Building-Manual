# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 1: Connection Settings and the HTTPS Implementation
# Section: 1.2 The Relay's HTTPS Implementation
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== VM220: RELAY TLS IMPLEMENTATION AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- TLS and server implementation references ---"
grep -n -C 3 -E \
  'ssl|HTTPServer|ThreadingHTTPServer|wrap_socket|certfile|keyfile|load_cert|serve_forever|API_TOKEN' \
  relay.py | sed -E \
  's/(API_TOKEN[[:space:]]*=).*/\1 <REDACTED>/'

echo
echo "--- Relay server startup section ---"
tail -70 relay.py | sed -E \
  's/(API_TOKEN[[:space:]]*=).*/\1 <REDACTED>/'

echo
echo "--- Service unit TLS-related metadata ---"
systemctl show ai-defense-relay.service \
  -p FragmentPath -p ExecStart -p EnvironmentFiles

echo
echo "--- Listener protocol metadata ---"
ss -lntp '( sport = :8765 )'

echo
echo "SOURCE_MODIFIED=NO"
echo "HTTP_REQUEST=NO"
echo "TLS_HANDSHAKE=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "SECRETS_DISPLAYED=NO"
