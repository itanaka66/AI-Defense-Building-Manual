# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.4 Enabling the Timer
# Run on: VM 230
# Script 7 of chapter 2 in this part

set -e

echo "===== RELOAD SYSTEMD CONFIGURATION ====="
systemctl daemon-reload

echo
echo "===== ENABLE DEPENDENCY MONITOR TIMER ====="
systemctl enable --now ai-defense-dependency-monitor.timer

echo
echo "===== TIMER STATUS ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l | head -18

echo
echo "===== NEXT SCHEDULE ====="
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-dependency-monitor.service \
  -p LoadState -p ActiveState -p SubState -p Result

echo
echo "===== EXISTING MONITORS UNCHANGED ====="
systemctl is-active ai-defense-execution-timeout.timer
systemctl is-active ai-defense-fss-verify.timer

echo
echo "===== TIMER ACTIVATION COMPLETE ====="
