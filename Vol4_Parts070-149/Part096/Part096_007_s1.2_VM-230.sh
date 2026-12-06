cd /opt/ai-defense-manager

echo "===== TIMER DEFINITIONS ====="
for unit in \
  ai-defense-notification-worker.timer \
  ai-defense-dependency-monitor.timer \
  ai-defense-execution-timeout.timer; do
  echo "--- $unit ---"
  systemctl cat "$unit" 2>/dev/null
done

echo
echo "===== APPLICATION SETTINGS DEFAULTS ====="
sed -n '1,150p' app/core/config.py

echo
echo "===== CURRENT SERVICE ENVIRONMENT FILE NAMES ====="
systemctl show ai-defense-manager.service \
  -p EnvironmentFiles --no-pager
