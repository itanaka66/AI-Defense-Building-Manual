echo "===== POSTGRESQL VM CONFIG ====="
qm config 151 2>/dev/null

echo "===== PROXMOX BACKUP JOBS ====="
pvesh get /cluster/backup --output-format yaml 2>/dev/null

echo "===== STORAGE CONTENT TYPES ====="
pvesm status
