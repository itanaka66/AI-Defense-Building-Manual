# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 2: Surveying the Proxmox Environment
# Section: 2.5 Checking Physical Disk Types and Thin Pools
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 2 in this part

lsblk -d -o NAME,ROTA,SIZE,MODEL,TRAN
