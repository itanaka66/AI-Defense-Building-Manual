# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.7 Registering the Agent
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 16 in this part

pct exec 109 -- /var/ossec/bin/agent-auth \
  -m 192.168.0.220 \
  -p 1515 \
  -A postgresql
