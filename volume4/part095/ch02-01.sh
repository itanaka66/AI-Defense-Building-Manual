# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 2: Refreshing the DB Backup
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== BACKUP RELATED PATHS ====="
find /opt/ai-defense-manager /var/backups \
  -maxdepth 3 -type f \
  \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' -o -name '*.backup' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %p\n' \
  2>/dev/null | sort -r | head -30

echo
echo "===== BACKUP RELATED SYSTEMD UNITS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'backup|sqlite|database' || true

echo
echo "===== CURRENT DB WAL FILES ====="
ls -l --time-style=long-iso \
  data/ai-defense.db \
  data/ai-defense.db-wal \
  data/ai-defense.db-shm \
  2>/dev/null
