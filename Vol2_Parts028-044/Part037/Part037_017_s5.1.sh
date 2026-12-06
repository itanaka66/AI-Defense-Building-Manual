echo "===== TEST CTID 110 ====="
if [ -e /etc/pve/lxc/110.conf ] || [ -e /etc/pve/qemu-server/110.conf ]; then
  echo "CTID_110=IN_USE"
else
  echo "CTID_110=FREE"
fi

echo "===== LOCAL-LVM CAPACITY ====="
pvesm status --storage local-lvm

echo "===== LOCAL BACKUP STORAGE CAPACITY ====="
df -hT /var/lib/vz

echo "===== SOURCE BACKUP ====="
stat -c '%n | %s bytes' /var/lib/vz/dump/vzdump-lxc-109-2026_11_22-13_25_49.tar.zst
