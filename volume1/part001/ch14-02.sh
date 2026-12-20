# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.2 Checking for an Existing Agent and the Route
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 14 in this part

pct exec 103 -- bash -c '
echo "===== WAZUH AGENT PACKAGE ====="
dpkg -l | grep -E "^ii\s+wazuh-agent" || echo "Wazuh Agent not installed"

echo "===== WAZUH AGENT SERVICE ====="
systemctl is-enabled wazuh-agent 2>/dev/null || true
systemctl is-active wazuh-agent 2>/dev/null || true

echo "===== NETWORK TO SECURITY CORE ====="
ip route get 192.168.0.220
'
