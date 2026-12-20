# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.1 Destination and Tools
# Run on: pve
# Script 1 of chapter 7 in this part

echo "===== BACKUP STORAGE DIRECTORY ====="
find /mnt/pve/backup -maxdepth 2 -printf '%M %u:%g %p\n' | sort

echo
echo "===== STORAGE MOUNT ====="
findmnt /mnt/pve/backup

echo
echo "===== STORAGE CAPACITY ====="
df -h /mnt/pve/backup
