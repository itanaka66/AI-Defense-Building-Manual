# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 4: Checks Before the First Run
# Section: 4.2 Timer, Job and Mount
# Run on: pve
# Script 2 of chapter 4 in this part

echo "===== SYSTEM TIME ====="
date '+%Y-%m-%d %H:%M:%S %Z'

echo
echo "===== POSTGRESQL BACKUP TIMER ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
systemctl list-timers pg-logical-backup.timer --all

echo
echo "===== POSTGRESQL BACKUP SERVICE ====="
systemctl show pg-logical-backup.service \
  -p LoadState -p ActiveState -p SubState -p Result -p ExecStart

echo
echo "===== PROXMOX LXC 109 BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json |
jq '{id,enabled,schedule,storage,vmid,mode,compress,prune-backups,repeat-missed}'

echo
echo "===== NFS MOUNT UNIT ====="
systemctl is-enabled mnt-pve-backup.mount
systemctl is-active mnt-pve-backup.mount
systemctl show mnt-pve-backup.mount \
  -p What -p Where -p Type -p ActiveState -p SubState -p NeedDaemonReload

echo
echo "===== NEXT BACKUP CALENDAR TIMES ====="
systemd-analyze calendar '*-*-* 02:00:00'
systemd-analyze calendar '*-*-* 03:00:00'
