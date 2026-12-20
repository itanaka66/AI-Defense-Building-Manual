# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 1: Checking Read Permissions on the Backups
# Section: 1.1 Current Permissions
# Run on: pve
# Script 1 of chapter 1 in this part

echo "===== BACKUP MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql
namei -l /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst

echo
echo "===== POSTGRESQL BACKUP DIRECTORIES ====="
find /mnt/pve/backup/postgresql -maxdepth 3 -type d \
  -printf '%M %u:%g %p\n' | sort

echo
echo "===== POSTGRESQL BACKUP FILE PERMISSIONS ====="
find /mnt/pve/backup/postgresql -maxdepth 3 -type f \
  -printf '%M %u:%g %s bytes %p\n' | sort

echo
echo "===== LXC 109 BACKUP FILE PERMISSIONS ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== POSTGRESQL BACKUP ACL ====="
if command -v getfacl >/dev/null 2>&1; then
  getfacl -p /mnt/pve/backup/postgresql \
    /mnt/pve/backup/postgresql/daily \
    /mnt/pve/backup/postgresql/daily/2026-11-22 \
    /mnt/pve/backup/postgresql/daily/2026-11-22/globals.sql
else
  echo "getfacl is not installed; POSIX mode was checked above."
fi
