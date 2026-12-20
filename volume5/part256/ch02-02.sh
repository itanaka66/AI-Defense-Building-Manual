# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 2: systemd
# Run on: VM 230
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path
import os

base = Path("/etc/systemd/system")
service = base / "ai-defense-firewall-inspect-worker.service"
timer = base / "ai-defense-firewall-inspect-worker.timer"

assert not service.exists(), f"already exists: {service}"
assert not timer.exists(), f"already exists: {timer}"

service_text = """[Unit]
Description=AI Defense Firewall Inspect Evidence Worker
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.firewall_inspect_worker --db-path /opt/ai-defense-manager/data/ai-defense.db --limit 1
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
"""

timer_text = """[Unit]
Description=Schedule AI Defense Firewall Inspect Evidence Worker

[Timer]
OnBootSec=25s
OnUnitActiveSec=15s
AccuracySec=1s
Unit=ai-defense-firewall-inspect-worker.service

[Install]
WantedBy=timers.target
"""

for path, content in ((service, service_text), (timer, timer_text)):
    tmp = path.with_name(path.name + ".tmp")
    with tmp.open("x", encoding="utf-8") as f:
        f.write(content)
        f.flush()
        os.fsync(f.fileno())
    os.chmod(tmp, 0o644)
    os.replace(tmp, path)

print("INSPECT_WORKER_SERVICE_CREATED")
print("INSPECT_WORKER_TIMER_CREATED")
PY
