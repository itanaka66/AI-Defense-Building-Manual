echo "===== LATEST BACKUP ERROR ====="
systemctl status ai-defense-db-backup.service --no-pager -l
journalctl -u ai-defense-db-backup.service -n 20 --no-pager

echo
echo "===== EFFECTIVE SERVICE SETTINGS ====="
systemctl cat ai-defense-db-backup.service
systemctl show ai-defense-db-backup.service \
  -p CapabilityBoundingSet -p ReadOnlyPaths -p ReadWritePaths \
  -p ProtectSystem -p ProtectHome -p PrivateTmp \
  -p RestrictFileSystems --no-pager

echo
echo "===== DATABASE DIRECTORY CONTENTS ====="
ls -lah /opt/ai-defense-manager/data/
stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/data

echo
echo "===== BACKUP DIRECTORY CONTENTS ====="
ls -lah /var/backups/ai-defense-manager/daily/

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
