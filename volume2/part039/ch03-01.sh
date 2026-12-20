# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 3: Investigating What to Back Up
# Section: 3.1 VMs and LXCs
# Run on: pve
# Script 1 of chapter 3 in this part

echo "===== VM INVENTORY ====="
qm list

echo "===== LXC INVENTORY (ID BELOW 400) ====="
pct list | awk 'NR == 1 || $1 < 400'

echo "===== VZDUMP CURRENT CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi

echo "===== BACKUP STORAGE STATUS ====="
pvesm status --storage truenas-backup
