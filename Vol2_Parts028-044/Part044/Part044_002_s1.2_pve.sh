echo "===== PCT RESTORE OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONTAINER CONFIG ====="
tar --use-compress-program=unzstd \
  -xOf /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== STORAGE STATUS ====="
pvesm status

echo
echo "===== EXISTING CONTAINER 109 CONFIG ====="
pct config 109
