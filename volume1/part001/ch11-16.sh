# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.7 Registering the Agent
# Run on: the Proxmox host (root@pve)
# Script 16 of chapter 11 in this part

/var/ossec/bin/agent-auth \
  -m 192.168.0.220 \
  -p 1515 \
  -A pve
