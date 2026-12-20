# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 10: Running It as a systemd Service
# Section: 10.2 Creating the Service Definition
# Run on: security-core VM 220 (root)
# Script 2 of chapter 10 in this part

cat > /etc/systemd/system/wazuh-collector.service <<'EOF'
[Unit]
Description=Wazuh Alert Collector to PostgreSQL
Documentation=local
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=wazuh-collector
Group=wazuh-collector

ExecStart=/usr/bin/python3 /usr/local/lib/wazuh-collector/collector.py

Restart=always
RestartSec=5
UMask=0077

# Process restrictions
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

# Filesystem access
ReadOnlyPaths=/var/ossec/logs/alerts
ReadOnlyPaths=/etc/ssl/certs/postgresql-server-ca.pem
ReadOnlyPaths=/usr/local/lib/wazuh-collector
ReadWritePaths=/var/lib/wazuh-collector

# Resource limits
MemoryMax=512M
CPUQuota=50%
TasksMax=32

[Install]
WantedBy=multi-user.target
EOF

echo "===== UNIT FILE CREATED ====="
stat -c '%U:%G %a %n' \
  /etc/systemd/system/wazuh-collector.service

echo
echo "===== UNIT CONTENT ====="
systemd-analyze verify /etc/systemd/system/wazuh-collector.service
