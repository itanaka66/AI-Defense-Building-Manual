# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 4: Why the LXC 109 Backup Failed
# Section: 4.1 Differences from the Previous Success
# Run on: pve
# Script 1 of chapter 4 in this part

echo "===== NFS MOUNT OPTIONS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/dump

echo
echo "===== BACKUP DIRECTORY METADATA ====="
stat -c '%A %a %U:%G uid=%u gid=%g %n' \
  /mnt/pve/backup \
  /mnt/pve/backup/dump

echo
echo "===== ACL OF BACKUP DIRECTORIES ====="
if command -v getfacl >/dev/null 2>&1; then
  getfacl -p /mnt/pve/backup /mnt/pve/backup/dump
else
  echo "getfacl command not installed"
fi

echo
echo "===== PREVIOUS SUCCESSFUL LXC109 BACKUP LOG ====="
cat /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== FAILED LXC109 BACKUP LOG ====="
cat /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.log

echo
echo "===== LXC109 CONFIGURATION (READ ONLY) ====="
pct config 109 | grep -E '^(unprivileged|rootfs|mp[0-9]+|features):'

echo
echo "===== NFS EXPORT VISIBILITY ====="
showmount -e 192.168.0.254
