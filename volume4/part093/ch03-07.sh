# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.3 Owners of the WAL and SHM Files
# Run on: VM 230
# Script 7 of chapter 3 in this part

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
