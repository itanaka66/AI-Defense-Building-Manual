# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 5: Installing Ubuntu Server
# Section: 5.3 Removing the Installation Media
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 5 in this part

qm set 220 --ide2 none,media=cdrom
