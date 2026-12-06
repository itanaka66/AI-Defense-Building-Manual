echo "===== ENABLE LXC 109 BACKUP JOB ====="
pvesh set /cluster/backup/lxc109-daily --enabled 1
echo "ENABLE_EXIT=$?"

echo
echo "===== VERIFY BACKUP JOB ====="
pvesh get /cluster/backup --output-format json

echo
echo "===== VERIFY NEXT RUN ====="
systemd-analyze calendar '*-*-* 03:00:00'

echo
echo "===== VERIFY STORAGE ====="
pvesm status --storage truenas-backup
