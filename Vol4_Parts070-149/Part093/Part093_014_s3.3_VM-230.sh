echo "===== BACKUP SCRIPT ====="
sed -n '1,240p' /usr/local/sbin/ai-defense-db-backup

echo
echo "===== EFFECTIVE SERVICE SETTINGS ====="
systemctl cat ai-defense-db-backup.service

echo
echo "===== BACKUP TIMER UNIT ====="
systemctl cat ai-defense-db-backup.timer

echo
echo "===== DATABASE SIDE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' /opt/ai-defense-manager/data/ai-defense.db*
