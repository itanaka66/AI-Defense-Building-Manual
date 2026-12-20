# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 1: Checking the Results of November 23
# Section: 1.1 The Three Scheduled Jobs
# Run on: pve
# Script 1 of chapter 1 in this part

echo "===== CURRENT TIME ====="
date '+%Y-%m-%d %H:%M:%S %Z'

echo
echo "===== POSTGRESQL BACKUP RESULT ====="
systemctl show pg-logical-backup.service \
  -p Result -p ExecMainCode -p ExecMainStatus -p ExecMainStartTimestamp -p ExecMainExitTimestamp

journalctl -u pg-logical-backup.service \
  --since "2026-11-23 00:00:00" \
  --no-pager -o short-iso

echo
echo "===== POSTGRESQL BACKUP GENERATIONS ====="
find /mnt/pve/backup/postgresql \
  -mindepth 2 -maxdepth 2 -type d \
  -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort

echo
echo "===== TODAY'S POSTGRESQL CHECKSUM ====="
if [ -f /mnt/pve/backup/postgresql/daily/2026-11-23/SHA256SUMS ]; then
  cd /mnt/pve/backup/postgresql/daily/2026-11-23
  sha256sum -c SHA256SUMS
else
  echo "TODAY_BACKUP_NOT_FOUND"
fi

echo
echo "===== LXC 109 BACKUP ARCHIVES ====="
find /mnt/pve/backup/dump -maxdepth 1 -type f \
  -name 'vzdump-lxc-109-*' \
  -printf '%TY-%Tm-%Td %TH:%TM %s %p\n' | sort

echo
echo "===== PROXMOX LXC 109 TASK HISTORY ====="
pvenode task list --vmid 109 --limit 10

echo
echo "===== TODAY'S ZFS SNAPSHOTS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/zfs/snapshot |
jq -r '.[] | select(.name | startswith("backup@") or startswith("backup/")) |
  ["NAME=\(.name)", "CREATED=\(.creation // "unknown")"] | join(" | ")'
