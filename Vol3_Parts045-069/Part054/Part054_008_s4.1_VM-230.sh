echo "===== VM230: WAZUH RELAY SOURCE PERMISSION PRECHECK ====="

cd /opt/ai-defense-manager

echo
echo "--- Service identity ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p SupplementaryGroups -p MainPID

echo
echo "--- Source and backup metadata ---"
stat -c '%n OWNER=%U GROUP=%G MODE=%a' \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/wazuh-response-sanitization-20261123/wazuh_relay.py

echo
echo "--- Parent directory permissions ---"
namei -l /opt/ai-defense-manager/app/services/wazuh_relay.py

echo
echo "--- Read access as service user ---"
runuser -u ai-defense -- test -r app/services/wazuh_relay.py
echo "SERVICE_USER_SOURCE_READABLE=$?"

echo
echo "--- Backup and source hashes ---"
sha256sum \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/wazuh-response-sanitization-20261123/wazuh_relay.py

echo
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
