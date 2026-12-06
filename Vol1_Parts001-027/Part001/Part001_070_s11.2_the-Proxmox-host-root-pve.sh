echo "===== Proxmox ====="
pveversion -v | head -n 5

echo "===== OS ====="
cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_CODENAME)='

echo "===== Architecture ====="
dpkg --print-architecture

echo "===== Network ====="
ping -c 3 192.168.0.220

echo "===== Existing Wazuh Agent ====="
dpkg -l | grep wazuh-agent || true
