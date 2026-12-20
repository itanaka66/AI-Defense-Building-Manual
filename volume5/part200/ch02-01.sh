# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 2: Combining Authorization and Right Registration
# Section: 2.1 Taking a Backup
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import hashlib, shutil, datetime; files=["app/services/firewall_authorization_transport.py","tests/test_firewall_authorization_transport_integration.py"]; stamp=datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ"); root=Path("backups")/("authorization-claim-link-"+stamp); root.mkdir(parents=True,exist_ok=False); [(shutil.copy2(Path(f),root/(Path(f).name+".pre-claim-link")),print(f,hashlib.sha256(Path(f).read_bytes()).hexdigest())) for f in files]; print("BACKUP_DIR",root); [(print(p.name,hashlib.sha256(p.read_bytes()).hexdigest())) for p in sorted(root.iterdir())]'
