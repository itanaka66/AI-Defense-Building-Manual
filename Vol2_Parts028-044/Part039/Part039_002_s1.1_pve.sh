echo "===== FSTAB NFS ENTRIES ====="
grep -nE 'nfs|/mnt/pve/backup' /etc/fstab || true

echo "===== SYSTEMD MOUNT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager

echo "===== MOUNT UNIT FILE ====="
systemctl cat mnt-pve-backup.mount

echo "===== PROXMOX NFS STORAGE REFERENCES ====="
grep -RniE '192\.168\.0\.254|/mnt/backup|/mnt/pve/backup' \
  /etc/pve/storage.cfg /etc/fstab /etc/systemd/system 2>/dev/null
