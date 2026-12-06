echo "===== LOCAL BACKUP VOLUME ====="
pvesm list local --content backup

echo "===== BACKUP CONFIG VIA VOLUME ID ====="
pvesm extractconfig local:backup/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst
