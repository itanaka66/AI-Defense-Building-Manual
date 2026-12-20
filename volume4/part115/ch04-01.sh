# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 4: The State of the Shadow API
# Section: 4.1 The Process
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: investigate the shadow API process and listening state
# Changes: none (read-only)

ps -ef | grep '[u]vicorn'

echo "===== PORT 8001 ====="
ss -lntp | grep ':8001' || echo "PORT_8001_NOT_LISTENING"

echo "===== PID FILE ====="
cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid 2>/dev/null || echo "PID_FILE_NOT_FOUND"
