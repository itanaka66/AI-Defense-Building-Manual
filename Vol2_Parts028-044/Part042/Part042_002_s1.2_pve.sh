echo "===== DUMP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/dump
stat -c '%A %a %U:%G %n' /mnt/pve/backup/dump

echo
echo "===== LXC 109 BACKUP FILE AND LOG ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== PROXMOX BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format yaml

echo
echo "===== VZDUMP CONFIGURATION ====="
if test -f /etc/vzdump.conf; then
  sed -n '1,160p' /etc/vzdump.conf
else
  echo "/etc/vzdump.conf does not exist"
fi
