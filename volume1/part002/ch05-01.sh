# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.1 Checking That the QEMU Guest Agent Responds
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 5 in this part

qm guest cmd 220 get-osinfo
