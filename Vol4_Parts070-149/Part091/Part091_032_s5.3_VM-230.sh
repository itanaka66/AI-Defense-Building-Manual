echo "===== CURRENT DROP-IN ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== EFFECTIVE EXECSTART ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager

echo
echo "===== TIMER STATUS (PRESERVE) ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl is-enabled ai-defense-dependency-monitor.timer

echo
echo "===== DROP-IN FILE ====="
ls -l /etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
cat /etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
