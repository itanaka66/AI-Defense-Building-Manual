# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.3 Are the Names and Directories Free?
# Run on: pve
# Script 5 of chapter 7 in this part

echo "===== BACKUP SCRIPT DIRECTORY ====="
ls -ld /usr/local/sbin

echo
echo "===== BACKUP STORAGE ROOT ====="
ls -ld /mnt/pve/backup
ls -ld /mnt/pve/backup/dump

echo
echo "===== LOCAL LOCK DIRECTORY ====="
ls -ld /run/lock
