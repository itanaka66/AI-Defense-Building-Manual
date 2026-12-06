echo "===== VZDUMP CONFIGURATION ====="
cat /etc/vzdump.conf

echo "===== SCHEDULED BACKUP JOBS ====="
pvesh get /cluster/backup --output-format json-pretty
