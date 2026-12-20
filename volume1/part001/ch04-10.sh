# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.5 Creating the VM
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 4 in this part

qm set 220 --efidisk0 ubuntu:1,efitype=4m,pre-enrolled-keys=1
