# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.5 Installing the Agent
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 16 in this part

pct exec 109 -- bash -c '
set -e
apt-get install -y wazuh-agent=4.14.10-1

echo "===== INSTALLED VERSION ====="
/var/ossec/bin/wazuh-agentd -V
'
