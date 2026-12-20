# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.6 Saving the Empty DB
# Run on: LXC401
# Script 10 of chapter 1 in this part

sha256sum /var/lib/firewall-executor/state.db /var/backups/nftables/firewall-executor-state.db.prebackup && python3 -c 'import sqlite3; p="/var/backups/nftables/firewall-executor-state.db.prebackup"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("integrity:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("operations:",c.execute("SELECT COUNT(*) FROM operations").fetchone()[0]); print("audit_events:",c.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]); c.close()'
