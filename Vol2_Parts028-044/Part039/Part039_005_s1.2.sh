echo "===== SYSTEMD UNIT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager -l

echo "===== SYSTEMD UNIT TIMESTAMPS ====="
systemctl show mnt-pve-backup.mount \
  -p FragmentPath -p ActiveState -p SubState \
  -p ActiveEnterTimestamp -p StateChangeTimestamp \
  -p InactiveEnterTimestamp -p NeedDaemonReload \
  -p What -p Where -p Type

echo "===== MOUNT UNIT JOURNAL ====="
journalctl -b -u mnt-pve-backup.mount --no-pager -o short-iso

echo "===== ACTUAL KERNEL MOUNT ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== PID 1 MOUNT TABLE ====="
grep ' /mnt/pve/backup ' /proc/1/mountinfo
