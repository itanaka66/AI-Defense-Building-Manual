# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.1 Investigating the Cause
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== DEPENDENCY SERVICE EFFECTIVE SANDBOX ====="
systemctl show ai-defense-dependency-monitor.service \
  -p User -p Group -p ProtectSystem -p ProtectHome \
  -p PrivateTmp -p PrivateDevices -p PrivateNetwork \
  -p ProtectKernelTunables -p ProtectKernelModules \
  -p ProtectControlGroups -p ReadOnlyPaths -p ReadWritePaths \
  -p InaccessiblePaths -p BindReadOnlyPaths

echo
echo "===== MANAGER SERVICE EFFECTIVE SANDBOX ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ProtectSystem -p ProtectHome \
  -p PrivateTmp -p PrivateDevices -p PrivateNetwork \
  -p ReadOnlyPaths -p ReadWritePaths \
  -p InaccessiblePaths -p BindReadOnlyPaths

echo
echo "===== DEPENDENCY SERVICE RECENT JOURNAL ====="
journalctl -u ai-defense-dependency-monitor.service \
  -n 30 --no-pager -o short-iso \
  | grep -Ei 'starting|started|finished|failed|denied|error|DEPENDENCY_MONITOR|DATABASE:'

echo
echo "===== DATABASE SIDE FILES ====="
find /opt/ai-defense-manager/data -maxdepth 1 -type f \
  -printf '%f %s bytes %m %u:%g\n' | sort

echo
echo "===== SYSTEMD SANDBOX COMPARISON COMPLETE ====="
