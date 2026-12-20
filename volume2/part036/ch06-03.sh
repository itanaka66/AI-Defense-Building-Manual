# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 6: Looking for Backups
# Section: 6.2 Backup Services and Files
# Run on: postgresql
# Script 3 of chapter 6 in this part

echo "===== /var/backups FILE INVENTORY ====="
find /var/backups -maxdepth 3 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM | %s bytes | %p\n' \
  2>/dev/null | sort -r

echo "===== BACKUP-RELATED CRON FILE NAMES ====="
find /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly \
  -maxdepth 1 -type f \
  \( -iname '*backup*' -o -iname '*postgres*' -o -iname '*pg*' \) \
  -printf '%p\n' 2>/dev/null
