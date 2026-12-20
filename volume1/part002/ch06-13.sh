# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.10 Checking That the Agents Reconnect
# Run on: the Proxmox host (root@pve)
# Script 13 of chapter 6 in this part

qm guest exec 220 -- /var/ossec/bin/agent_control -lc
