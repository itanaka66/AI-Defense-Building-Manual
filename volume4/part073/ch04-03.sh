# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 4: Applying It to the Relay and Fetching
# Section: 4.2 Restarting the Relay
# Run on: VM 220
# Script 3 of chapter 4 in this part

set -u

echo "===== 1. PROCESS STATUS ====="
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
ps -p "$PID" -o pid=,stat=,etime=,comm=,args=

echo
echo "===== 2. LISTENING SOCKETS ====="
ss -ltnp | grep -E '(:8765[[:space:]]|State)' || true

echo
echo "===== 3. JOURNAL SINCE RESTART ====="
journalctl -u ai-defense-relay.service \
  --since "2026-11-26 23:53:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== 4. LOCAL HEALTH HTTP CHECK ====="
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\nCONNECT=%{time_connect}s\nTOTAL=%{time_total}s\n' \
  http://192.168.0.220:8765/health || true

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== DIAGNOSTIC COMPLETE ====="
