# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 1: LXC401's State DB
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c 'import sqlite3,os,stat; src="/var/lib/firewall-executor/state.db"; dst="/var/lib/firewall-executor/state.db.bak-inspect-rollout-20261220"; assert not os.path.exists(dst), "BACKUP_ALREADY_EXISTS"; a=sqlite3.connect("file:"+src+"?mode=ro",uri=True); b=sqlite3.connect(dst); a.backup(b); b.close(); a.close(); os.chown(dst,0,0); os.chmod(dst,0o600); c=sqlite3.connect("file:"+dst+"?mode=ro",uri=True); print("backup_integrity:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("backup_tables:",[r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name")]); c.close(); s=os.stat(dst); print("backup_metadata:",oct(stat.S_IMODE(s.st_mode)),s.st_uid,s.st_gid,s.st_size,dst)'
