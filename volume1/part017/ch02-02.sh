# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 2: The systemd Service
# Section: 2.1 The Unit File
# Run on: VM 230
# Script 2 of chapter 2 in this part

cat > /etc/systemd/system/ai-defense-manager.service <<'UNIT'
[Unit]
Description=AI Defense Manager API
After=network.target
Wants=network.target

[Service]
Type=simple
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager

ExecStart=/opt/ai-defense-manager/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000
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

MemoryMax=1G
TasksMax=64
LimitNOFILE=4096

[Install]
WantedBy=multi-user.target
UNIT
