# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 4: Running It with a Timer
# Section: 4.3 Enabling the Timer
# Run on: VM 230
# Script 3 of chapter 4 in this part

set -eu

echo "===== 1. RELOAD SYSTEMD UNIT DEFINITIONS ====="
systemctl daemon-reload
echo "DAEMON_RELOAD=OK"

echo
echo "===== 2. ENABLE AND START ONLY THE TIMEOUT TIMER ====="
systemctl enable --now ai-defense-execution-timeout.timer
echo "TIMER_ENABLE_START=OK"

echo
echo "===== 3. TIMER STATE ====="
systemctl show ai-defense-execution-timeout.timer \
  -p LoadState -p UnitFileState -p ActiveState -p SubState \
  -p NextElapseUSecMonotonic -p LastTriggerUSec

echo
echo "===== 4. MONITOR SERVICE STATE ====="
systemctl show ai-defense-execution-timeout.service \
  -p LoadState -p ActiveState -p SubState \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== 5. MONITOR SERVICE RECENT LOG ====="
journalctl -u ai-defense-execution-timeout.service \
  -n 20 --no-pager

echo
echo "===== 6. API SERVICE STATE (MUST REMAIN UNCHANGED) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
