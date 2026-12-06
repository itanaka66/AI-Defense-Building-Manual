pct exec 109 -- bash -c '
echo "===== REQUIRED COMMANDS ====="
command -v curl || true
command -v gpg || true

echo "===== EXISTING WAZUH AGENT ====="
if dpkg -l wazuh-agent 2>/dev/null | grep "^ii"; then
    echo "Wazuh Agent already installed"
else
    echo "Wazuh Agent not installed"
fi

echo "===== NETWORK TO WAZUH MANAGER ====="
timeout 3 bash -c "</dev/tcp/192.168.0.220/1514" \
  && echo "TCP 1514 CONNECT OK" \
  || echo "TCP 1514 CONNECT FAILED"

timeout 3 bash -c "</dev/tcp/192.168.0.220/1515" \
  && echo "TCP 1515 CONNECT OK" \
  || echo "TCP 1515 CONNECT FAILED"
'
