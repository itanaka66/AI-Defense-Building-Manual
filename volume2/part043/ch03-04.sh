# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 3: Mounting After Waiting for TrueNAS
# Section: 3.4 Effect on the November 23 Backups
# Run on: pve
# Script 4 of chapter 3 in this part

echo "===== NFS MOUNT CONFIRMATION ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== POSTGRESQL BACKUP SCRIPT ====="
sed -n '1,260p' /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== POSTGRESQL DAILY BACKUP DIRECTORIES ====="
find /mnt/pve/backup/postgresql/daily \
  -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>&1 | sort

echo
echo "===== NOVEMBER 23 POSTGRESQL BACKUP FILES ====="
if [ -d /mnt/pve/backup/postgresql/daily/2026-11-23 ]; then
  find /mnt/pve/backup/postgresql/daily/2026-11-23 \
    -maxdepth 2 -type f -printf '%P %s bytes\n' | sort
else
  echo "2026-11-23 DAILY DIRECTORY NOT FOUND"
fi

echo
echo "===== POSTGRESQL BACKUP MANIFESTS ====="
find /mnt/pve/backup/postgresql/daily/2026-11-23 \
  -maxdepth 2 -type f \( -iname '*sha256*' -o -iname '*manifest*' -o -iname '*metadata*' \) \
  -print 2>&1

echo
echo "===== LXC109 BACKUP ARCHIVES ====="
find /mnt/pve/backup/dump \
  -maxdepth 1 -type f -name 'vzdump-lxc-109-*' \
  -printf '%f %s bytes\n' 2>&1 | sort

echo
echo "===== LXC109 TEMPORARY FILES ====="
find /mnt/pve/backup/dump \
  -maxdepth 1 -name 'vzdump-lxc-109-*.tmp' \
  -printf '%f %s bytes\n' 2>&1

echo
echo "===== LATEST LXC109 BACKUP TASK LOG ====="
pvenode task log 'UPID:pve:0010D698:00B3FB4F:6B032DA9:vzdump:109:root@pam:' 2>&1 | tail -60

echo
echo "===== TRUE NAS BACKUP DATASET SNAPSHOTS ====="
zfs list -t snapshot -o name,creation \
  | grep '^backup@' | sort
