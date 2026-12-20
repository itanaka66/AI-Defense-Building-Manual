# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 3: Safety Checks
# Section: 3.3 DB Isolation and Production
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the running state and start time of the production service
# Changes: none (read-only)

echo "===== PRODUCTION SERVICE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p ActiveEnterTimestamp \
  -p ExecMainStartTimestamp

echo "===== PRODUCTION HEALTH ====="
curl --max-time 5 -sS -o /dev/null \
  -w 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health
