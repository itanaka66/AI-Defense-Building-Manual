# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 1: Checking Read Permissions on the Backups
# Section: 1.5 State of the Scheduled Backups
# Run on: pve
# Script 5 of chapter 1 in this part

echo "===== POSTGRESQL BACKUP TIMER ====="
systemctl status pg-logical-backup.timer --no-pager -l

echo
echo "===== POSTGRESQL BACKUP SERVICE ====="
systemctl status pg-logical-backup.service --no-pager -l

echo
echo "===== POSTGRESQL BACKUP TIMER SCHEDULE ====="
systemctl list-timers --all pg-logical-backup.timer --no-pager

echo
echo "===== POSTGRESQL BACKUP RECENT LOG ====="
journalctl -u pg-logical-backup.service -n 40 --no-pager

echo
echo "===== PROXMOX LXC BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format yaml

echo
echo "===== PROXMOX BACKUP TASKS ====="
pvenode task list --vmid 109 --limit 10
