sed -i '/^Documentation=local$/d' \
  /etc/systemd/system/wazuh-collector.service

echo "===== UPDATED UNIT ====="
cat -n /etc/systemd/system/wazuh-collector.service

echo
echo "===== SYSTEMD VERIFY ====="
systemd-analyze verify /etc/systemd/system/wazuh-collector.service

echo
echo "===== VERIFY EXIT CODE ====="
echo $?
