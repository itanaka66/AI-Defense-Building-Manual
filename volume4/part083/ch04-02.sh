# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 4: Running It with a Timer
# Section: 4.2 Checking as the Service User
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. IMPORT PREFLIGHT AS ai-defense ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.cli.execution_timeout_monitor import (
    CLAIMED_TIMEOUT_SECONDS,
    EXECUTING_TIMEOUT_SECONDS,
    run_monitor,
)
print("CLI_IMPORT=OK")
print("CLAIMED_TIMEOUT_SECONDS=", CLAIMED_TIMEOUT_SECONDS)
print("EXECUTING_TIMEOUT_SECONDS=", EXECUTING_TIMEOUT_SECONDS)
print("MONITOR_FUNCTION_IMPORTED=YES")
PY

echo
echo "===== 2. PROJECT PATH ACCESS ====="
namei -l /opt/ai-defense-manager/venv/bin/python
namei -l /opt/ai-defense-manager/app/cli/execution_timeout_monitor.py

echo
echo "===== 3. DATABASE ACCESS METADATA ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/data \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== 4. ai-defense DATABASE PERMISSIONS ====="
runuser -u ai-defense -- test -r \
  /opt/ai-defense-manager/data/ai-defense.db \
  && echo "DB_READ_ACCESS=OK" \
  || echo "DB_READ_ACCESS=FAILED"

runuser -u ai-defense -- test -w \
  /opt/ai-defense-manager/data \
  && echo "DB_DIRECTORY_WRITE_ACCESS=OK" \
  || echo "DB_DIRECTORY_WRITE_ACCESS=FAILED"

echo
echo "===== 5. SYSTEMD SECURITY ANALYSIS ====="
systemd-analyze security ai-defense-execution-timeout.service --no-pager || true

echo
echo "===== 6. TIMER STILL DISABLED ====="
systemctl is-enabled ai-defense-execution-timeout.timer 2>/dev/null || true
systemctl is-active ai-defense-execution-timeout.timer 2>/dev/null || true

echo
echo "===== 7. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
