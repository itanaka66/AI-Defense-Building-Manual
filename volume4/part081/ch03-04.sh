# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 3: Checking in Production
# Section: 3.2 Whether the Running Process Has the Recovery API
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== LIVE RECOVERY ROUTE PROBE ====="

curl --silent --show-error --max-time 5 \
  --request OPTIONS \
  --dump-header - \
  --output /dev/null \
  http://127.0.0.1:8000/api/v1/recovery/00000000-0000-0000-0000-000000000001/resolve

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
