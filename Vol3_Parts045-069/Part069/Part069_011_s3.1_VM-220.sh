set -uo pipefail

echo "===== VM220: WAZUH RELOAD IMPLEMENTATION INSPECTION ====="

echo
echo "--- 1. Reload branch ---"
sed -n '620,690p' /var/ossec/bin/wazuh-control

echo
echo "--- 2. Reload-related function definitions ---"
grep -n -E '^[[:space:]]*(reload_service|restart_service|is_systemd)\(\)' \
  /var/ossec/bin/wazuh-control || true

echo
echo "--- 3. Reload-related systemd units ---"
grep -R -n -i 'ExecReload\|reload' \
  /usr/lib/systemd/system/wazuh-manager.service \
  /lib/systemd/system/wazuh-manager.service 2>/dev/null || true

echo
echo "READ_ONLY_INSPECTION=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
