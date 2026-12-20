# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 2: A Script That Writes Out the Wazuh Platform's Numbers
# Section: 2.3 Service and Timer
# Run on: VM 220
# Script 4 of chapter 2 in this part

cat > /etc/systemd/system/wazuh-platform-metrics.service <<'UNIT'
[Unit]
Description=Export Wazuh Platform health metrics for Node Exporter

[Service]
Type=oneshot
User=root
Group=root
UMask=0022
ExecStart=/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
TimeoutStartSec=30

NoNewPrivileges=true
PrivateTmp=true
PrivateDevices=true
ProtectSystem=strict
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
ProtectHostname=true
ProtectClock=true
RestrictSUIDSGID=true
LockPersonality=true
MemoryDenyWriteExecute=true
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6

ReadOnlyPaths=/var/ossec
ReadWritePaths=/var/lib/prometheus/node-exporter
UNIT

cat > /etc/systemd/system/wazuh-platform-metrics.timer <<'UNIT'
[Unit]
Description=Periodic Wazuh Platform metrics update

[Timer]
OnBootSec=45s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=wazuh-platform-metrics.service

[Install]
WantedBy=timers.target
UNIT

echo "===== SYSTEMD UNIT VALIDATION ====="
systemd-analyze verify \
  /etc/systemd/system/wazuh-platform-metrics.service \
  /etc/systemd/system/wazuh-platform-metrics.timer
echo "VERIFY_EXIT=$?"

echo "===== CREATED FILES ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/wazuh-platform-metrics.service \
  /etc/systemd/system/wazuh-platform-metrics.timer
