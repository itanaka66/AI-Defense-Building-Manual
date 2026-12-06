qm guest exec 220 -- bash -c '
systemctl restart wazuh-manager

echo "===== MANAGER STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== MANAGER START TIME ====="
systemctl show wazuh-manager -p ActiveEnterTimestamp
'
