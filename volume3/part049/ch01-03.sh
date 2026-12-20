# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 1: Examining the Relay
# Section: 1.3 How the Returned Data Is Built
# Run on: VM 220
# Script 3 of chapter 1 in this part

echo "===== VM220: RELAY RESPONSE CONTRACT REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Endpoint and response construction locations ---"
grep -n -E \
  '(/v1/alerts|alerts|JSONResponse|jsonify|return |rule\.groups|rule\.level|rule\.id|decoder\.name|agent\.id)' \
  relay.py

echo
echo "--- Source with line numbers ---"
nl -ba relay.py | sed -n '1,280p'

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
