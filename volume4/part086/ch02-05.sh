# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.3 Creating the Service and Timer
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== MANAGER SERVICE SECURITY ====="
systemctl cat ai-defense-manager.service | grep -E \
  '^(User|Group|WorkingDirectory|ExecStart|UMask|NoNewPrivileges|PrivateTmp|PrivateDevices|PrivateNetwork|ProtectSystem|ProtectHome|ProtectKernel|ProtectControlGroups|LockPersonality|MemoryDenyWriteExecute|RestrictSUIDSGID|CapabilityBoundingSet|ReadWritePaths)='

echo
echo "===== EXECUTION MONITOR SECURITY ====="
systemctl cat ai-defense-execution-timeout.service | grep -E \
  '^(User|Group|WorkingDirectory|ExecStart|UMask|NoNewPrivileges|PrivateTmp|PrivateDevices|PrivateNetwork|ProtectSystem|ProtectHome|ProtectKernel|ProtectControlGroups|LockPersonality|MemoryDenyWriteExecute|RestrictSUIDSGID|CapabilityBoundingSet|ReadWritePaths)='

echo
echo "===== CLI FILE OWNERSHIP ====="
stat -c '%A %U:%G %n' \
  app/cli/dependency_monitor.py \
  app/services/dependency_monitor.py

echo
echo "===== SERVICE USER PROJECT ACCESS ====="
sudo -u ai-defense test -r app/cli/dependency_monitor.py \
  && echo "CLI_READABLE=YES" || echo "CLI_READABLE=NO"
sudo -u ai-defense test -r app/services/dependency_monitor.py \
  && echo "SERVICE_READABLE=YES" || echo "SERVICE_READABLE=NO"

echo
echo "===== SYSTEMD UNIT NAME AVAILABILITY ====="
for unit in ai-defense-dependency-monitor.service ai-defense-dependency-monitor.timer; do
  if systemctl cat "$unit" >/dev/null 2>&1; then
    echo "$unit: EXISTS"
  else
    echo "$unit: NOT_FOUND"
  fi
done

echo
echo "===== UNIT DESIGN CHECK COMPLETE ====="
