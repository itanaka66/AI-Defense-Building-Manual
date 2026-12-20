# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 2: Refreshing the DB Backup
# Run on: VM 230
# Script 5 of chapter 2 in this part

systemctl start ai-defense-db-backup.service

echo "===== BACKUP RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp

echo
echo "===== LATEST BACKUP ====="
find /var/backups/ai-defense-manager/daily \
  -maxdepth 1 -type f -name 'ai-defense-*.db' \
  -printf '%T@ %s %p\n' | sort -nr | head -3

echo
echo "===== BACKUP LOG ====="
journalctl -u ai-defense-db-backup.service \
  --no-pager -n 12 -o short-iso
