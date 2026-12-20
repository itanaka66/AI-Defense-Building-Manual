# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.5 Restarting
# Run on: VM 230
# Script 6 of chapter 4 in this part

echo "===== VM230: ACTIVATE DOS PROTECTION ====="

systemctl restart ai-defense-manager.service
RESTART_EXIT=$?

echo "RESTART_EXIT=$RESTART_EXIT"

echo
echo "--- Service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Process and listener ---"
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState

ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "--- Health endpoint ---"
curl --max-time 5 -sS -w '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- Effective Uvicorn arguments ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
python3 - "$PID" <<'PY'
import pathlib
import sys

raw = pathlib.Path(f"/proc/{sys.argv[1]}/cmdline").read_bytes()
for arg in raw.decode(errors="replace").split("\0"):
    if arg:
        print(arg)
PY

echo
echo "OLLAMA_CONFIGURATION_CHANGED=NO"
echo "WAZUH_CONFIGURATION_CHANGED=NO"
echo "POSTGRES_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
