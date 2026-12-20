# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 12: Inventory of VMs and LXCs to Monitor
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 12 in this part

echo "===== VMs ====="
qm list

echo "===== LXCs ====="
pct list
