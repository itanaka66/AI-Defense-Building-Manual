echo "===== NFS MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE ====="
pvesm status --storage truenas-backup

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json
