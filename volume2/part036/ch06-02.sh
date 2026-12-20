# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 6: Looking for Backups
# Section: 6.2 Backup Services and Files
# Run on: postgresql
# Script 2 of chapter 6 in this part

echo "===== BACKUP RELATED SYSTEMD UNITS ====="
systemctl list-timers --all --no-pager | grep -Ei 'backup|postgres|pgbackrest|barman|borg|restic|rclone|snapshot'
echo "===== BACKUP RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'backup|postgres|pgbackrest|barman|borg|restic|rclone'
echo "===== COMMON BACKUP DIRECTORIES ====="
for d in /var/backups /backup /backups /srv/backup /mnt/backup; do
    if [ -d "$d" ]; then
        stat -c '%A %U:%G %n' "$d"
    fi
done
