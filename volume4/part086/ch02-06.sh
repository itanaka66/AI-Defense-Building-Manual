# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.3 Creating the Service and Timer
# Run on: VM 230
# Script 6 of chapter 2 in this part

set -e

cat > /etc/systemd/system/ai-defense-dependency-monitor.service <<'EOF'
[Unit]
Description=AI Defense External Dependency Monitor
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor
TimeoutStartSec=30s
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
EOF

cat > /etc/systemd/system/ai-defense-dependency-monitor.timer <<'EOF'
[Unit]
Description=Run AI Defense External Dependency Monitor Every 5 Minutes

[Timer]
OnBootSec=3min
OnUnitActiveSec=5min
AccuracySec=30s
Unit=ai-defense-dependency-monitor.service

[Install]
WantedBy=timers.target
EOF

echo "===== CREATED UNIT FILES ====="
systemd-analyze verify \
  /etc/systemd/system/ai-defense-dependency-monitor.service \
  /etc/systemd/system/ai-defense-dependency-monitor.timer

echo
echo "===== SERVICE UNIT ====="
sed -n '1,100p' /etc/systemd/system/ai-defense-dependency-monitor.service

echo
echo "===== TIMER UNIT ====="
sed -n '1,80p' /etc/systemd/system/ai-defense-dependency-monitor.timer

echo
echo "===== UNIT FILE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/ai-defense-dependency-monitor.service \
  /etc/systemd/system/ai-defense-dependency-monitor.timer

echo
echo "UNIT_CREATION=COMPLETE"
echo "SYSTEMD_RELOAD=NOT_PERFORMED"
echo "TIMER_ENABLE=NOT_PERFORMED"
echo "SERVICE_START=NOT_PERFORMED"
