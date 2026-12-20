# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 3: Running It Every 15 Seconds
# Section: 3.1 The Service
# Run on: VM 220
# Script 1 of chapter 3 in this part

cat > /etc/systemd/system/wazuh-collector-metrics.service <<'EOF'
[Unit]
Description=Export Wazuh Collector metrics for Node Exporter
After=network-online.target

[Service]
Type=oneshot
User=root
Group=root
UMask=0022
ExecStart=/usr/bin/python3 /usr/local/sbin/wazuh-collector-metrics.py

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
RestrictAddressFamilies=AF_UNIX

ReadOnlyPaths=/var/lib/wazuh-collector
ReadOnlyPaths=/var/ossec/logs/alerts
ReadWritePaths=/var/lib/prometheus/node-exporter

[Install]
WantedBy=multi-user.target
EOF

systemd-analyze verify /etc/systemd/system/wazuh-collector-metrics.service
echo "VERIFY_EXIT=$?"
