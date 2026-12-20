# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 4: Running It with a Timer
# Section: 4.3 Enabling the Timer
# Run on: VM 230
# Script 5 of chapter 4 in this part

echo "===== 1. TIMEOUT TIMER SCHEDULE ====="
systemctl list-timers --all --no-pager | grep -E 'NEXT|ai-defense-execution-timeout'

echo
echo "===== 2. TIMER PROPERTIES ====="
systemctl show ai-defense-execution-timeout.timer \
  -p ActiveState -p UnitFileState \
  -p LastTriggerUSec -p NextElapseUSecRealtime

echo
echo "===== 3. LAST MONITOR RESULT ====="
systemctl show ai-defense-execution-timeout.service \
  -p ActiveState -p Result -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== 4. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
