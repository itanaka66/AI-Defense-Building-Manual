# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 5: Proxmox Startup Order
# Section: 5.2 Setting the Order
# Run on: pve
# Script 2 of chapter 5 in this part

qm set 220 --onboot 1 --startup order=1,up=120
