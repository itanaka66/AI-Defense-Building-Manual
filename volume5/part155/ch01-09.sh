# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.6 Saving the Empty DB
# Run on: LXC401
# Script 9 of chapter 1 in this part

umask 077; python3 -c 'import sqlite3; src=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); dst=sqlite3.connect("/var/backups/nftables/firewall-executor-state.db.prebackup"); src.backup(dst); dst.close(); src.close(); print("BACKUP_CREATED")'
