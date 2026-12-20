# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.5 Creating the VM
# Run on: the Proxmox host (root@pve)
# Script 12 of chapter 4 in this part

qm set 220 --ide2 local:iso/ubuntu-24.04.5-live-server-amd64.iso,media=cdrom
