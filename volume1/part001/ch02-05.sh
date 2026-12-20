# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 2: Surveying the Proxmox Environment
# Section: 2.3 Checking Disks and Link State in Detail
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 2 in this part

for id in 113 114 119 120 121 123 208 209; do
  echo "===== LXC $id ====="
  pct config "$id" 2>/dev/null
done
