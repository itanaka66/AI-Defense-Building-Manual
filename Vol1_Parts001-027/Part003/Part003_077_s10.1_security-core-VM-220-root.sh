echo "===== EXISTING UNIT ====="
systemctl status wazuh-collector.service --no-pager || true

echo
echo "===== UNIT FILE ====="
if [ -e /etc/systemd/system/wazuh-collector.service ]; then
    ls -l /etc/systemd/system/wazuh-collector.service
    cat /etc/systemd/system/wazuh-collector.service
else
    echo "No existing unit file"
fi

echo
echo "===== EXECUTION USER ====="
id wazuh-collector

echo
echo "===== SCRIPT PERMISSIONS ====="
stat -c '%U:%G %a %n' \
  /usr/local/lib/wazuh-collector/collector.py \
  /var/lib/wazuh-collector \
  /etc/wazuh-collector \
  /etc/wazuh-collector/.pgpass
