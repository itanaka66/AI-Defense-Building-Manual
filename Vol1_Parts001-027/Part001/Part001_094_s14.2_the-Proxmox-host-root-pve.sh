pct exec 103 -- bash -c '
echo "===== WAZUH AGENT PACKAGE ====="
dpkg -l | grep -E "^ii\s+wazuh-agent" || echo "Wazuh Agent not installed"

echo "===== WAZUH AGENT SERVICE ====="
systemctl is-enabled wazuh-agent 2>/dev/null || true
systemctl is-active wazuh-agent 2>/dev/null || true

echo "===== NETWORK TO SECURITY CORE ====="
ip route get 192.168.0.220
'
