# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.8 Registering the Agent
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 15 in this part

pct exec 105 -- /var/ossec/bin/agent-auth \
  -m 192.168.0.220 \
  -p 1515 \
  -A lxc-grafana
