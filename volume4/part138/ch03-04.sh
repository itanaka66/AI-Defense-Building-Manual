# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 3: Tightening File Permissions
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether the shadow's uvicorn.pid matches a real process
# Changes: none (read-only)

pid=$(cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid); case "$pid" in ''|*[!0-9]*) echo "Invalid PID file";; *) ps -p "$pid" -o pid,user,comm,args;; esac
