# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 3: Restarting the Relay
# Section: 3.2 Checking the Listening Port
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== VM220: RELAY POST-RESTART LISTENER CHECK ====="

echo
echo "--- TCP listener ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState

echo
echo "--- Source hash ---"
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_REQUEST=NOT_PERFORMED"
