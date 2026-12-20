# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 2: Starting and Checking CTID 310
# Section: 2.5 Sorting Out the Errors in the Log
# Run on: pve
# Script 6 of chapter 2 in this part

echo "===== CT310 POSTGRESQL LOG TIMELINE ====="
pct exec 310 -- bash -c '
echo "--- First log entries ---"
head -n 25 /var/log/postgresql/postgresql-17-main.log

echo
echo "--- Latest log entries ---"
tail -n 35 /var/log/postgresql/postgresql-17-main.log
'

echo
echo "===== CT310 POSTGRESQL START TIME ====="
pct exec 310 -- systemctl show postgresql@17-main \
  -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp

echo
echo "===== CT310 SYSTEM BOOT TIME ====="
pct exec 310 -- uptime -s

echo
echo "===== BACKUP ARCHIVE TIMESTAMP ====="
stat -c 'File=%n%nSize=%s bytes%nModified=%y' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst

echo
echo "===== CT310 CURRENT STATUS ====="
pct status 310
