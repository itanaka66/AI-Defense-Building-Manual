# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 3: Fixing the Address the Relay Allows
# Section: 3.1 Where the Old Address Remains
# Run on: VM 220
# Script 1 of chapter 3 in this part

echo "===== VM220: VM230 OLD IP REFERENCE AUDIT ====="

echo
echo "--- Relay application references ---"
grep -RInE \
  '192\.168\.0\.(33|221)' \
  /opt/ai-defense-relay \
  --exclude='*.pyc' \
  2>/dev/null

echo
echo "--- Systemd unit references ---"
grep -nE '192\.168\.0\.(33|221)' \
  /etc/systemd/system/ai-defense-relay.service \
  /etc/systemd/system/ai-defense-relay.service.d/* \
  2>/dev/null

echo
echo "--- Relay service metadata (environment values excluded) ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- Current Relay listener ---"
ss -lntp '( sport = :8765 )'

echo
echo "CONFIGURATION_CHANGED=NO"
echo "NETWORK_REQUESTS=NO"
echo "CREDENTIALS_DISPLAYED=NO"
