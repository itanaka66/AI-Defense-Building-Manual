# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.1 The Script, Service and Timer
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== SERVICE STATUS ====="
systemctl status ai-defense-db-backup.service --no-pager -l

echo
echo "===== SERVICE JOURNAL ====="
journalctl -u ai-defense-db-backup.service -n 50 --no-pager

echo
echo "===== SCRIPT METADATA ====="
stat -c '%A %a %U:%G %n' /usr/local/sbin/ai-defense-db-backup
head -8 /usr/local/sbin/ai-defense-db-backup

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /var/backups/ai-defense-manager/daily

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
