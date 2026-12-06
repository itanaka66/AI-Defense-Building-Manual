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
