# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.2 Checking with a Temporary Unit
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== READ-ONLY DB / WRITABLE SIDECAR PROBE ====="

systemd-run --quiet --wait --pipe --collect \
  --unit=ai-defense-db-wal-probe \
  -p User=ai-defense \
  -p Group=ai-defense \
  -p WorkingDirectory=/opt/ai-defense-manager \
  -p ProtectSystem=strict \
  -p ProtectHome=yes \
  -p PrivateTmp=yes \
  -p PrivateDevices=yes \
  -p ProtectKernelTunables=yes \
  -p ProtectKernelModules=yes \
  -p ProtectControlGroups=yes \
  -p NoNewPrivileges=yes \
  -p CapabilityBoundingSet= \
  -p ReadWritePaths=/opt/ai-defense-manager/data \
  -p ReadOnlyPaths=/opt/ai-defense-manager/data/ai-defense.db \
  /opt/ai-defense-manager/venv/bin/python -c '
from app.services.readiness import check_database_readiness
from app.services.analysis_history import DB_PATH
print("DB_PATH:", DB_PATH)
print("READINESS:", check_database_readiness())
'

echo
echo "===== WAL PROBE COMPLETE ====="
