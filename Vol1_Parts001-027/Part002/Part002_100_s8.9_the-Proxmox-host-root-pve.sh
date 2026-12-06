qm guest exec 220 -- bash -c '
set -e

echo "===== RESTART WAZUH MANAGER ====="
systemctl restart wazuh-manager

echo
echo "===== SERVICE STATUS ====="
systemctl is-active wazuh-manager

echo
echo "===== ANALYSISD PROCESS ====="
pgrep -a wazuh-analysisd
'
