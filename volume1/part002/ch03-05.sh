# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.6 Registering the systemd Service
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 3 in this part

pct exec 109 -- bash -c 'cat > /etc/systemd/system/postgresql-wazuh-filter.service <<'"'"'EOF'"'"'
[Unit]
Description=PostgreSQL sanitized event filter for Wazuh
After=local-fs.target
Wants=local-fs.target

[Service]
Type=simple
User=root
Group=root
ExecStart=/usr/bin/python3 /usr/local/sbin/postgresql-wazuh-filter.py
Restart=always
RestartSec=5
UMask=0027

# Security restrictions
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
ProtectHostname=true
ProtectClock=true
PrivateDevices=true
RestrictSUIDSGID=true
LockPersonality=true
MemoryDenyWriteExecute=true
ReadOnlyPaths=/var/log/postgresql
ReadWritePaths=/var/log/postgresql-wazuh

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload

echo "===== SYSTEMD UNIT VALIDATION ====="
systemd-analyze verify /etc/systemd/system/postgresql-wazuh-filter.service

echo "===== SERVICE DEFINITION ====="
systemctl cat postgresql-wazuh-filter.service
'
