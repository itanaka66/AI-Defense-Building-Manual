# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 3: Checking in Production
# Section: 3.2 Whether the Running Process Has the Recovery API
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. FASTAPI APPLICATION CONFIGURATION ====="
grep -nE 'FastAPI\(|openapi_url|docs_url|redoc_url|recovery_router|include_router' \
  app/main.py

echo
echo "===== 2. RECOVERY ROUTER SOURCE ====="
sed -n '1,240p' app/api/recovery.py

echo
echo "===== 3. SYSTEMD EXECUTION CONFIGURATION ====="
systemctl show ai-defense-manager.service \
  -p ExecStart -p WorkingDirectory -p EnvironmentFiles \
  -p MainPID -p ActiveState -p SubState

echo
echo "===== 4. LIVE PROCESS COMMAND LINE ====="
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
if [ -n "$PID" ] && [ "$PID" != "0" ]; then
  tr '\0' ' ' < "/proc/$PID/cmdline"
  echo
else
  echo "NO_MAIN_PID"
fi

echo
echo "===== 5. SOURCE COMPILE CHECK ====="
venv/bin/python -m compileall -q app
echo "COMPILE_EXIT=$?"
