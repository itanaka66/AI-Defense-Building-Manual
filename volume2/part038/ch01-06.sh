# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 1: LVM-thin Capacity
# Section: 1.3 Where Backups Are Kept, and Jobs
# Run on: pve
# Script 6 of chapter 1 in this part

echo "===== VZDUMP CONFIGURATION ====="
cat /etc/vzdump.conf

echo "===== SCHEDULED BACKUP JOBS ====="
pvesh get /cluster/backup --output-format json-pretty
