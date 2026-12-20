# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 10 — Chapter 1: Creating the AI Defense Manager (VM 230)
# Section: 1.1 Checking the Location and Free Space
# Run on: Proxmox host pve (root)
# Script 1 of chapter 1 in this part

lvs -a -o vg_name,lv_name,lv_size,data_percent,metadata_percent
