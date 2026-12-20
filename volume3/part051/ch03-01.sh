# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 3: Testing with /health
# Section: 3.1 An Endpoint That Does Not Query the Indexer
# Run on: VM 220
# Script 1 of chapter 3 in this part

echo "===== VM220: RELAY NON-INDEXER TEST ENDPOINT AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- HTTP handler routes and response paths ---"
grep -n -E \
  'def do_|urlsplit|parse_qs|send_json|indexer|alerts|health|status|method_not_allowed' \
  relay.py

echo
echo "--- Route dispatch context ---"
sed -n '125,265p' relay.py |
  sed -E 's/(API_TOKEN|INDEXER_PASSWORD|INDEXER_AUTH)[[:space:]]*=.*/\1 = <REDACTED>/'

echo
echo "SOURCE_MODIFIED=NO"
echo "HTTP_REQUEST=NO"
echo "WAZUH_INDEXER_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
echo "CREDENTIALS_DISPLAYED=NO"
