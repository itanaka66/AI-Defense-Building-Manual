# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 4: Running It with a Timer
# Section: 4.3 Enabling the Timer
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== 1. MONITOR SERVICE STATUS ====="
systemctl status ai-defense-execution-timeout.service --no-pager -l

echo
echo "===== 2. MONITOR PROCESS ====="
pgrep -a -u ai-defense -f 'execution_timeout_monitor' || true

echo
echo "===== 3. MONITOR JOURNAL ====="
journalctl -u ai-defense-execution-timeout.service \
  --since "10 minutes ago" --no-pager -o short-iso

echo
echo "===== 4. TIMER STATUS ====="
systemctl status ai-defense-execution-timeout.timer --no-pager -l

echo
echo "===== 5. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
