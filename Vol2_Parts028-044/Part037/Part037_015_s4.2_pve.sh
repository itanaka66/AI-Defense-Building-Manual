echo "===== PROXMOX BACKUP METADATA ====="
pvesm extractconfig /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst

echo "===== POSTGRESQL BACKUP CONTENTS ====="
tar --zstd -tf /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst \
  | grep -E '^(\./)?var/lib/postgresql/|^(\./)?etc/postgresql/' \
  | head -n 30
