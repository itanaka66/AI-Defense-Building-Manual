# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 1: Before Applying to Production
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && install -d -m 700 /var/backups/ai-defense-manager && ./venv/bin/python -c 'import sqlite3,pathlib,datetime; src=pathlib.Path("data/ai-defense.db"); dst=pathlib.Path("/var/backups/ai-defense-manager/ai-defense-"+datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")+".db"); a=sqlite3.connect("file:"+str(src.resolve())+"?mode=ro",uri=True); b=sqlite3.connect(dst); a.backup(b); print("BACKUP",dst); print("SIZE",dst.stat().st_size); print("INTEGRITY",b.execute("PRAGMA integrity_check").fetchone()[0]); print("FOREIGN_KEYS",b.execute("PRAGMA foreign_key_check").fetchall()); b.close(); a.close(); dst.chmod(0o600)'
