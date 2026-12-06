# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: investigate the registration and records of principal_id in the production DB
# Changes: none (read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); ts=[r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name")]; print("TABLES:",ts); [(print("PRINCIPAL_COLUMN:",t,col,"VALUES:",[r[0] for r in c.execute("SELECT DISTINCT \""+col+"\" FROM \""+t+"\" WHERE \""+col+"\" IS NOT NULL LIMIT 50")])) for t in ts for col in [x[1] for x in c.execute("PRAGMA table_info(\""+t+"\")")] if "principal" in col.lower()]; c.close()'
