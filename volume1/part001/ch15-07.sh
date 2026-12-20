# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.6 Installing the Agent
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 15 in this part

pct exec 105 -- apt-get install -y wazuh-agent=4.14.10-1
