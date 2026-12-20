# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.10 Checking the Agent Log
# Run on: the Proxmox host (root@pve)
# Script 22 of chapter 11 in this part

grep -i rootcheck /var/ossec/logs/ossec.log | tail -n 20
