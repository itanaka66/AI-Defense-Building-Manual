# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.3 Are the Names and Directories Free?
# Run on: pve
# Script 4 of chapter 7 in this part

echo "===== POSTGRESQL BACKUP UNIT COLLISION CHECK ====="
for f in \
  /usr/local/sbin/pg-logical-backup.sh \
  /etc/systemd/system/pg-logical-backup.service \
  /etc/systemd/system/pg-logical-backup.timer
do
  if [ -e "$f" ]; then
    ls -l "$f"
  else
    echo "NOT_EXISTS: $f"
  fi
done

echo
echo "===== DAILY 02:00 JST SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 02:00:00'

echo
echo "===== EXISTING RELATED SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend | grep -Ei 'postgres.*backup|pg.*backup' || true
