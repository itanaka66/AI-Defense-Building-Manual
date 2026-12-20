# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.3 Owners of the WAL and SHM Files
# Run on: VM 230
# Script 9 of chapter 3 in this part

set -e

UNIT=/etc/systemd/system/ai-defense-db-backup.service

echo "===== ADD CAP_CHOWN ====="
sed -i \
  's/^CapabilityBoundingSet=.*/CapabilityBoundingSet=CAP_DAC_READ_SEARCH CAP_DAC_OVERRIDE CAP_CHOWN/' \
  "$UNIT"

echo
echo "===== VALIDATE AND RELOAD ====="
systemd-analyze verify "$UNIT"
systemctl daemon-reload
systemctl show ai-defense-db-backup.service \
  -p CapabilityBoundingSet --no-pager

echo
echo "===== RUN BACKUP ====="
systemctl start ai-defense-db-backup.service
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus --no-pager

echo
echo "===== RECENT BACKUP LOG ====="
journalctl -u ai-defense-db-backup.service -n 8 --no-pager

echo
echo "===== DATABASE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' /opt/ai-defense-manager/data/ai-defense.db*
