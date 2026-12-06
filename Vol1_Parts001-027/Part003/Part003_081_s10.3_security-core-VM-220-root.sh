systemctl daemon-reload

systemctl start wazuh-collector.service

echo "===== SERVICE STATUS ====="
systemctl status wazuh-collector.service --no-pager -l

echo
echo "===== RECENT JOURNAL ====="
journalctl -u wazuh-collector.service -n 30 --no-pager
