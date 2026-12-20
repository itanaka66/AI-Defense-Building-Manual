# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 3: Adding import re
# Section: 3.4 Restarting the Relay
# Run on: VM 220
# Script 4 of chapter 3 in this part

echo "===== VM220: RESTART AI DEFENSE RELAY ====="

systemctl restart ai-defense-relay.service

echo
echo "--- Service status ---"
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p Group

echo
echo "--- Listener verification ---"
ss -lntp '( sport = :8765 )'

echo
echo "--- Recent service journal (no credentials) ---"
journalctl -u ai-defense-relay.service -n 15 --no-pager \
  -o short-iso-precise

echo
echo "--- Source integrity ---"
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "INDEXER_REQUESTED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
