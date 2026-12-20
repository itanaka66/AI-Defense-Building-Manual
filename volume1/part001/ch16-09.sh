# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.8 Starting the Agent
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 16 in this part

pct exec 109 -- bash -c '
set -e
systemctl enable --now wazuh-agent

echo "===== SERVICE STATUS ====="
systemctl status wazuh-agent --no-pager -l
'
