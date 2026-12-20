# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 1: Checking Read Permissions on the Backups
# Section: 1.4 Checking After the Change
# Run on: pve
# Script 4 of chapter 1 in this part

echo "===== DUMP DIRECTORY AFTER CHANGE ====="
stat -c '%A %a %U:%G %n' /mnt/pve/backup/dump
namei -l /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst

echo
echo "===== DUMP DIRECTORY ACL ====="
getfacl -p /mnt/pve/backup/dump

echo
echo "===== POSTGRESQL BACKUP PERMISSIONS (UNCHANGED CHECK) ====="
stat -c '%A %a %U:%G %n' \
  /mnt/pve/backup/postgresql \
  /mnt/pve/backup/postgresql/daily \
  /mnt/pve/backup/postgresql/daily/2026-11-22 \
  /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql

echo
echo "===== NFS MOUNT STILL ACTIVE ====="
findmnt -T /mnt/pve/backup
