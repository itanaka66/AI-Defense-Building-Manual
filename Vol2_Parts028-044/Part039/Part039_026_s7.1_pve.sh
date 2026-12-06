echo "===== BACKUP STORAGE DIRECTORY ====="
find /mnt/pve/backup -maxdepth 2 -printf '%M %u:%g %p\n' | sort

echo
echo "===== STORAGE MOUNT ====="
findmnt /mnt/pve/backup

echo
echo "===== STORAGE CAPACITY ====="
df -h /mnt/pve/backup
