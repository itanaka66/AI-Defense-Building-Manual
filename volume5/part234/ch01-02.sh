# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 1: Before Applying to Production
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'import sqlite3,pathlib; p=pathlib.Path("data/ai-defense.db").resolve(); c=sqlite3.connect("file:"+str(p)+"?mode=ro",uri=True); print("DB_SIZE_BYTES",p.stat().st_size); print("INTEGRITY",c.execute("PRAGMA integrity_check").fetchone()[0]); print("FOREIGN_KEY_CHECK",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()' && df -h /opt/ai-defense-manager/data && systemctl show ai-defense-notification-worker.service -p ExecStart -p User -p Group -p EnvironmentFiles
