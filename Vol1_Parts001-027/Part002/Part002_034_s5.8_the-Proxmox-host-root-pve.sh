qm guest exec 220 -- bash -c '
systemctl restart wazuh-manager

echo "===== MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== RECENT MANAGER LOG ====="
journalctl -u wazuh-manager -n 25 --no-pager
'
