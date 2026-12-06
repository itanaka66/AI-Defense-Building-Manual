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
