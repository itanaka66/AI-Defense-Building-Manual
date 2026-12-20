# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 2: Surveying the Proxmox Environment
# Section: 2.5 Checking Physical Disk Types and Thin Pools
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 2 in this part

lvs -a -o vg_name,lv_name,lv_size,data_percent,metadata_percent
