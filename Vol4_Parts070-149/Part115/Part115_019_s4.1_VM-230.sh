# Run on: ai-defense-manager VM
# Run as: root
# Purpose: investigate the shadow API process and listening state
# Changes: none (read-only)

ps -ef | grep '[u]vicorn'

echo "===== PORT 8001 ====="
ss -lntp | grep ':8001' || echo "PORT_8001_NOT_LISTENING"

echo "===== PID FILE ====="
cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid 2>/dev/null || echo "PID_FILE_NOT_FOUND"
