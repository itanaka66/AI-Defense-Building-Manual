# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.10 Checking the Agent Log
# Run on: the Proxmox host (root@pve)
# Script 23 of chapter 11 in this part

grep -Ei 'ERROR|WARNING|CRITICAL' /var/ossec/logs/ossec.log | tail -n 30
