# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.2 Adding Permissions
# Run on: VM 230
# Script 3 of chapter 3 in this part

set -euo pipefail

UNIT=/etc/systemd/system/ai-defense-db-backup.service

echo "===== UPDATE SQLITE WAL ACCESS ====="
sed -i \
  -e '\|^ReadOnlyPaths=/opt/ai-defense-manager/data$|d' \
  "$UNIT"

grep -q '^ReadWritePaths=/opt/ai-defense-manager/data$' "$UNIT" || \
  sed -i '/^ReadWritePaths=\/var\/backups\/ai-defense-manager\/daily$/a ReadWritePaths=/opt/ai-defense-manager/data' "$UNIT"

echo
echo "===== VALIDATE AND RELOAD ====="
systemd-analyze verify "$UNIT"
systemctl daemon-reload

echo
echo "===== RUN BACKUP ====="
systemctl reset-failed ai-defense-db-backup.service
systemctl start ai-defense-db-backup.service

echo
echo "===== RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-db-backup.service -n 15 --no-pager

echo
echo "===== BACKUP FILES ====="
find /var/backups/ai-defense-manager/daily -maxdepth 1 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %m %u:%g %f\n' | sort -r

echo
echo "===== TIMER STATE (MUST REMAIN DISABLED) ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
