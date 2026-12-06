echo "===== PROXMOX STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== STORAGE STATUS ====="
pvesm status

echo "===== BACKUP DIRECTORY ====="
findmnt -T /mnt/pve/backup
df -hT /mnt/pve/backup

echo "===== VZDUMP CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi
