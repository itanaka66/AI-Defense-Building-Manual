# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 1: Checking the Approval API Routes
# Section: 1.3 Whether Code Is Applied Automatically
# Run on: VM 230
# Script 3 of chapter 1 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. SYSTEMD UNIT DEFINITION ====="
systemctl cat ai-defense-manager.service

echo
echo "===== 2. SERVICE PROCESS CONFIGURATION ====="
systemctl show ai-defense-manager.service \
  -p Type -p MainPID -p ExecStart -p ExecReload \
  -p KillSignal -p Restart -p TimeoutStopUSec \
  -p ActiveState -p SubState -p NRestarts

echo
echo "===== 3. PROCESS TREE ====="
ps -eo pid,ppid,user,stat,lstart,comm,args \
  | grep -E '[u]vicorn|[p]ython.*app.main|[a]i-defense-manager'

echo
echo "===== 4. UVICORN RELOAD AND WORKER OPTIONS ====="
./venv/bin/python - <<'PY'
import inspect
from uvicorn import Config

print("UVICORN_CONFIG_SOURCE=", inspect.getfile(Config))
print("RELOAD_DEFAULT=", inspect.signature(Config).parameters["reload"].default)
print("WORKERS_DEFAULT=", inspect.signature(Config).parameters["workers"].default)
PY

echo
echo "===== 5. RELEVANT SOURCE CONFIGURATION ====="
grep -RInE --include='*.py' \
  'uvicorn\.run|reload[[:space:]]*=|workers[[:space:]]*=|watchfiles|WatchFiles' \
  app 2>/dev/null || true

echo
echo "===== 6. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
