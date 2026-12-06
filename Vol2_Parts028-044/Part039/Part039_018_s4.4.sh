echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== LOCAL-LVM STORAGE CONFIGURATION ====="
grep -A8 -B1 '^lvmthin: local-lvm' /etc/pve/storage.cfg

echo
echo "===== LOCAL-LVM STATUS ====="
pvesm status --storage local-lvm

echo
echo "===== BACKUP STORAGE CONFIGURATION ====="
grep -A8 -B1 '^dir: truenas-backup' /etc/pve/storage.cfg

echo
echo "===== BACKUP DIRECTORY ====="
ls -ld /mnt/pve/backup /mnt/pve/backup/dump
