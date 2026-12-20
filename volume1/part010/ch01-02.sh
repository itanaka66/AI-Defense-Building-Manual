# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 10 — Chapter 1: Creating the AI Defense Manager (VM 230)
# Section: 1.1 Checking the Location and Free Space
# Run on: Proxmox host pve (root)
# Script 2 of chapter 1 in this part

pvs -o pv_name,vg_name,pv_size,pv_free
