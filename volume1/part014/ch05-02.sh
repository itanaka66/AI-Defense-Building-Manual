# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.1 The Unit File
# Run on: security-core VM 220 (root)
# Script 2 of chapter 5 in this part

cat > /etc/systemd/system/ai-defense-relay.service <<'UNIT'
[Unit]
Description=AI Defense Wazuh Alert Read-only Relay
After=network.target wazuh-indexer.service
Wants=network.target

[Service]
Type=simple
User=ai-defense-relay
Group=ai-defense-relay
WorkingDirectory=/opt/ai-defense-relay

LoadCredential=relay-token:/etc/credstore/ai-defense-relay-token
LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password
LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca
LoadCredential=server-cert:/etc/credstore/ai-defense-relay-server-cert
LoadCredential=server-key:/etc/credstore/ai-defense-relay-server-key

ExecStart=/opt/ai-defense-relay/venv/bin/python /opt/ai-defense-relay/relay.py
Restart=on-failure
RestartSec=5
UMask=0077

NoNewPrivileges=yes
CapabilityBoundingSet=
AmbientCapabilities=
PrivateTmp=yes
PrivateDevices=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectKernelLogs=yes
ProtectControlGroups=yes
ProtectClock=yes
ProtectHostname=yes
ProtectProc=invisible
ProcSubset=pid
RestrictSUIDSGID=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictRealtime=yes
SystemCallArchitectures=native
RestrictAddressFamilies=AF_INET

MemoryMax=256M
TasksMax=32
LimitNOFILE=1024

[Install]
WantedBy=multi-user.target
UNIT
