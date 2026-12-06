echo "===== SERVICE STATUS ====="
systemctl status ai-defense-db-backup.service --no-pager -l

echo
echo "===== LATEST SERVICE JOURNAL ====="
journalctl -u ai-defense-db-backup.service -n 30 --no-pager

echo
echo "===== EFFECTIVE SERVICE CONFIG ====="
systemctl cat ai-defense-db-backup.service

echo
echo "===== SYSTEMD SANDBOX PROPERTIES ====="
systemctl show ai-defense-db-backup.service \
  -p User -p Group -p CapabilityBoundingSet \
  -p AmbientCapabilities -p NoNewPrivileges \
  -p ProtectSystem -p ProtectHome \
  -p ReadOnlyPaths -p ReadWritePaths \
  -p InaccessiblePaths -p RestrictFileSystems \
  --no-pager

echo
echo "===== DATABASE DIRECTORY ACCESS ====="
namei -l /opt/ai-defense-manager/data/ai-defense.db
