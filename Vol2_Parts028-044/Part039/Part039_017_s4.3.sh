echo "===== POSTGRESQL DATA DIRECTORY ====="
pct exec 109 -- du -sh /var/lib/postgresql/17/main
pct exec 109 -- du -sh /var/lib/postgresql/17/main/base
pct exec 109 -- du -sh /var/lib/postgresql/17/main/pg_wal

echo
echo "===== PGVECTOR PACKAGE ====="
pct exec 109 -- dpkg-query -W -f='${Package} ${Version}\n' postgresql-17-pgvector 2>/dev/null
pct exec 109 -- ls -l /usr/share/postgresql/17/extension/vector.control

echo
echo "===== NFS BACKUP CAPACITY ====="
findmnt /mnt/pve/backup
df -hP /mnt/pve/backup
pvesm status --storage truenas-backup
