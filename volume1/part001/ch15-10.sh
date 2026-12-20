# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.9 Starting the Agent
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 15 in this part

pct exec 105 -- bash -c '
systemctl enable --now wazuh-agent
systemctl status wazuh-agent --no-pager
'
