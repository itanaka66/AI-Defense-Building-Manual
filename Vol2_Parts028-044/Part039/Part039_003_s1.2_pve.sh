echo "===== KERNEL MOUNT TABLE ====="
grep -E ' /mnt/pve/backup ' /proc/mounts

echo "===== FINDMNT DETAILS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== SYSTEMD MOUNT PROPERTIES ====="
systemctl show mnt-pve-backup.mount \
  -p ActiveState -p SubState -p What -p Where -p Type -p FragmentPath

echo "===== UUID DEVICE CHECK ====="
blkid -U 8cab893f-75f0-478d-842b-e94558853d14

echo "===== BLOCK DEVICE DETAILS ====="
lsblk -o NAME,TYPE,FSTYPE,UUID,SIZE,MOUNTPOINTS
