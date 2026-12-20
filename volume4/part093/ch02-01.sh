# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 2: The Current State of Backups
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== AI DEFENSE RELATED TIMERS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'ai-defense|backup|fss|sqlite' || true

echo
echo "===== BACKUP RELATED SERVICES ====="
systemctl list-unit-files --type=service --no-pager \
  | grep -Ei 'ai-defense|backup|fss|sqlite' || true

echo
echo "===== BACKUP DIRECTORIES ====="
find /opt/ai-defense-manager /var/backups /root \
  -maxdepth 3 -type d \
  \( -iname '*backup*' -o -iname '*ai-defense*' -o -iname '*fss*' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %m %u:%g %p\n' 2>/dev/null \
  | head -60

echo
echo "===== DATABASE AND WAL FILES ====="
ls -lah /opt/ai-defense-manager/data/

echo
echo "===== BACKUP REFERENCES IN PROJECT ====="
grep -RniE 'backup|sqlite.*backup|VACUUM INTO|ai-defense\.db' \
  /opt/ai-defense-manager/scripts \
  /opt/ai-defense-manager/app \
  /etc/systemd/system 2>/dev/null \
  | head -80 || true

echo
echo "===== JOURNAL PERSISTENCE ====="
journalctl --disk-usage
ls -ld /var/log/journal 2>/dev/null || true
