# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether the shadow's uvicorn.pid matches a real process
# Changes: none (read-only)

pid=$(cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid); case "$pid" in ''|*[!0-9]*) echo "PIDファイル不正";; *) ps -p "$pid" -o pid,user,comm,args;; esac
