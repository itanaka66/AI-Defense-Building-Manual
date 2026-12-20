# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 2: The Current State of Backups
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -euo pipefail

echo "===== AI DEFENSE BACKUP FILES ====="
find /var/backups/ai-defense-manager \
     /root/ai-defense-manager-backups \
     /root/ai-defense-backup-20261121-012803 \
     /root/ai-defense-backup-privacy-sqlite-20261121 \
     -maxdepth 3 -type f \
     -printf '%TY-%Tm-%Td %TH:%TM:%TS %s bytes %m %u:%g %p\n' \
     2>/dev/null | sort -r | head -100

echo
echo "===== BACKUP DIRECTORY SIZES ====="
du -sh /var/backups/ai-defense-manager \
       /root/ai-defense-manager-backups \
       /root/ai-defense-backup-20261121-012803 \
       /root/ai-defense-backup-privacy-sqlite-20261121 \
       2>/dev/null || true

echo
echo "===== BACKUP SCRIPTS ====="
find /opt/ai-defense-manager /usr/local/sbin /usr/local/bin \
     -maxdepth 3 -type f \
     \( -iname '*backup*' -o -iname '*restore*' \) \
     -printf '%m %u:%g %p\n' 2>/dev/null | head -80

echo
echo "===== BACKUP RELATED SYSTEMD DEFINITIONS ====="
grep -RniE 'ai-defense-manager-backups|/var/backups/ai-defense-manager|sqlite.*backup|VACUUM INTO' \
     /etc/systemd/system /etc/cron.d /etc/cron.daily /etc/cron.weekly \
     /usr/local/sbin /usr/local/bin 2>/dev/null | head -100 || true

echo
echo "===== CURRENT DB METADATA ====="
stat -c 'PATH=%n SIZE=%s MODE=%a OWNER=%U:%G MTIME=%y' \
  /opt/ai-defense-manager/data/ai-defense.db
