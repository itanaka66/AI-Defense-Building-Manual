# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 4: Running It with a Timer
# Section: 4.1 Creating the Service and Timer
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. CHECK TARGET FILES ====="
for f in \
  /etc/systemd/system/ai-defense-execution-timeout.service \
  /etc/systemd/system/ai-defense-execution-timeout.timer
do
    if [ -e "$f" ] || [ -L "$f" ]; then
        echo "ABORT: target already exists: $f"
        exit 1
    fi
done
echo "TARGETS_AVAILABLE=YES"

echo
echo "===== 2. CREATE ONESHOT SERVICE ====="
cat > /etc/systemd/system/ai-defense-execution-timeout.service <<'EOF'
[Unit]
Description=AI Defense Execution Timeout Monitor
After=local-fs.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.execution_timeout_monitor
TimeoutStartSec=2min
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
PrivateNetwork=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
ReadWritePaths=/opt/ai-defense-manager/data
EOF
chmod 0644 /etc/systemd/system/ai-defense-execution-timeout.service
echo "SERVICE_FILE_CREATED"

echo
echo "===== 3. CREATE TIMER ====="
cat > /etc/systemd/system/ai-defense-execution-timeout.timer <<'EOF'
[Unit]
Description=Periodic AI Defense Execution Timeout Monitoring

[Timer]
OnBootSec=2min
OnUnitActiveSec=60s
AccuracySec=10s
Unit=ai-defense-execution-timeout.service

[Install]
WantedBy=timers.target
EOF
chmod 0644 /etc/systemd/system/ai-defense-execution-timeout.timer
echo "TIMER_FILE_CREATED"

echo
echo "===== 4. STATIC UNIT VALIDATION ====="
systemd-analyze verify \
  /etc/systemd/system/ai-defense-execution-timeout.service \
  /etc/systemd/system/ai-defense-execution-timeout.timer
echo "SYSTEMD_VERIFY_EXIT=0"

echo
echo "===== 5. UNIT FILE METADATA ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/ai-defense-execution-timeout.service \
  /etc/systemd/system/ai-defense-execution-timeout.timer

echo
echo "===== 6. TIMER ACTIVATION STATE ====="
systemctl is-enabled ai-defense-execution-timeout.timer 2>/dev/null || true
systemctl is-active ai-defense-execution-timeout.timer 2>/dev/null || true

echo
echo "===== 7. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
