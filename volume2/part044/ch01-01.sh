# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 1: Checking the Backup System
# Section: 1.1 Catalog, Job and Boot Dependencies
# Run on: pve
# Script 1 of chapter 1 in this part

echo "===== PVE BACKUP CATALOG ====="
pvesm list truenas-backup --content backup --vmid 109

echo
echo "===== LXC109 SCHEDULED JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

echo
echo "===== NFS MOUNT READINESS DEPENDENCY ====="
systemctl show mnt-pve-backup.mount \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p Requires \
  -p After

echo
echo "===== TRUENAS READINESS SERVICE ====="
systemctl show truenas-nfs-ready.service \
  -p LoadState \
  -p ActiveState \
  -p SubState

echo
echo "===== BACKUP ARCHIVE AND LOG ====="
ls -lh \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  /var/log/vzdump/lxc-109.log
