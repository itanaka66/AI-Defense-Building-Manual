# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 2: Applying to Production
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:data/ai-defense.db?mode=ro",uri=True); names=[r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" AND name LIKE \"%notification%outbox%\" ORDER BY name")]; print("OUTBOX_TABLES",names); [(print("TABLE",n,"COUNTS",c.execute("SELECT status,COUNT(*) FROM "+chr(34)+n+chr(34)+" GROUP BY status ORDER BY status").fetchall())) for n in names]; c.close()'
