# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 2: Surveying the Proxmox Environment
# Section: 2.3 Checking Disks and Link State in Detail
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 2 in this part

pvesm config
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT
lvs -a -o vg_name,lv_name,lv_size,data_percent,metadata_percent
