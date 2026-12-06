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
