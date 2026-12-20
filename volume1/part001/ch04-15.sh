# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.7 Checking the VM Settings
# Run on: the Proxmox host (root@pve)
# Script 15 of chapter 4 in this part

qm config 220 | grep -E '^(ide2|boot|scsi0):'
