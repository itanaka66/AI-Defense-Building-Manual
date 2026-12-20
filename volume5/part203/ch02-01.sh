# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 2: Installing the Drop-in Files
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /etc/systemd/system && python3 -c '
from pathlib import Path
targets = [
    Path("ai-defense-firewall-authorization-transport.service.d/hardening.conf"),
    Path("ai-defense-firewall-claim-transport.service.d/hardening.conf"),
]
lines = [
    "[Service]",
    "ProtectClock=yes",
    "ProtectKernelLogs=yes",
    "ProtectHostname=yes",
    "ProtectProc=invisible",
    "ProcSubset=pid",
    "RestrictRealtime=yes",
    "SystemCallArchitectures=native",
]
content = "\n".join(lines) + "\n"
if any(path.exists() for path in targets):
    raise SystemExit("ABORT: target drop-in already exists")
for path in targets:
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_name(path.name + ".tmp")
    temp.write_text(content, encoding="utf-8")
    temp.replace(path)
    print("CREATED", path)
'
