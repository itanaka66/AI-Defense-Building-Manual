# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 2: Refreshing the DB Backup
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== BACKUP SCRIPT ====="
sed -n '1,260p' /usr/local/sbin/ai-defense-db-backup

echo
echo "===== BACKUP SERVICE ====="
systemctl cat ai-defense-db-backup.service

echo
echo "===== BACKUP TIMER ====="
systemctl cat ai-defense-db-backup.timer

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
stat -c '%A %a %U:%G %n' \
  /var/backups/ai-defense-manager \
  /var/backups/ai-defense-manager/daily

echo
echo "===== BACKUP FILE PERMISSIONS ====="
find /var/backups/ai-defense-manager -maxdepth 2 -type f \
  -name '*.db' -printf '%M %u:%g %s %p\n' 2>/dev/null | sort
