cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,260p' app/cli/dependency_monitor.py

echo
echo "===== ACTIVE MONITOR TIMER ====="
systemctl list-timers --all --no-pager | grep -E 'dependency|NEXT|LEFT' || true

echo
echo "===== MONITOR SERVICE UNIT ====="
systemctl cat dependency-monitor.service 2>/dev/null || true

echo
echo "===== MONITOR TIMER UNIT ====="
systemctl cat dependency-monitor.timer 2>/dev/null || true

echo
echo "===== SYSTEMD DROP-IN FILES ====="
find /etc/systemd/system -maxdepth 3 -type f \
  \( -iname '*dependency*' -o -path '*/dependency-monitor.service.d/*' \) \
  -print 2>/dev/null

echo
echo "===== PRODUCTION DATABASE METADATA ONLY ====="
stat -c 'path=%n size=%s mode=%a owner=%U:%G' \
  /opt/ai-defense-manager/data/ai-defense.db
