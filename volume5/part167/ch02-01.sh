# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 167 — Chapter 2: systemd Units
# Section: 2.1 Creating the Service and Timer
# Run on: VM 230
# Script 1 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

units = {
    "/etc/systemd/system/ai-defense-firewall-authorization-transport.service": """[Unit]
Description=AI Defense Firewall Authorization Outbox Transport
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.firewall_authorization_transport --db-path /opt/ai-defense-manager/data/ai-defense.db --limit 1
TimeoutStartSec=25s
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
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6
ReadWritePaths=/opt/ai-defense-manager/data /run/lock
""",
    "/etc/systemd/system/ai-defense-firewall-authorization-transport.timer": """[Unit]
Description=Run AI Defense Firewall Authorization Transport Frequently

[Timer]
OnBootSec=15s
OnUnitActiveSec=10s
AccuracySec=1s
Unit=ai-defense-firewall-authorization-transport.service

[Install]
WantedBy=timers.target
""",
}

for name, content in units.items():
    path = Path(name)
    if path.exists():
        raise SystemExit(f"Refusing to overwrite existing unit: {name}")

for name, content in units.items():
    Path(name).write_text(content, encoding="utf-8")
    Path(name).chmod(0o644)
    print(f"created: {name}")
PY
