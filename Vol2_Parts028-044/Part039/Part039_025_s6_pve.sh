echo "===== REGISTERED BACKUP JOB ====="
pvesh get /cluster/backup --output-format json-pretty

echo
echo "===== BACKUP JOB CONFIGURATION ====="
cat /etc/pve/jobs.cfg
