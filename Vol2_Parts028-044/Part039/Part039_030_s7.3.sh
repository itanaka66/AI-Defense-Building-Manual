echo "===== BACKUP SCRIPT DIRECTORY ====="
ls -ld /usr/local/sbin

echo
echo "===== BACKUP STORAGE ROOT ====="
ls -ld /mnt/pve/backup
ls -ld /mnt/pve/backup/dump

echo
echo "===== LOCAL LOCK DIRECTORY ====="
ls -ld /run/lock
