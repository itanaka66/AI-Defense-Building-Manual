# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.2 Checks Before Installation
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 16 in this part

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
