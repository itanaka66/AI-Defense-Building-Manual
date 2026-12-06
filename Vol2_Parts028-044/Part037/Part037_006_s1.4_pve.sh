echo "===== LOCAL STORAGE FILESYSTEM ====="
df -hT /var/lib/vz

echo "===== LOCAL STORAGE MOUNT ====="
findmnt -T /var/lib/vz

echo "===== EXISTING BACKUP DIRECTORY ====="
ls -lah /var/lib/vz/dump/ 2>/dev/null
