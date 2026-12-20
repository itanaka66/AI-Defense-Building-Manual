# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 176 — Chapter 1: Checking the Current State
# Run on: LXC401
# Script 1 of chapter 1 in this part

printf '%s\n' '=== EXECUTOR STATUS ==='; printf '%s\n' '{"action":"status"}' | /usr/local/libexec/firewall-executor; printf '%s\n' '=== LIVE NFT RULESET ==='; nft -a list table inet filter; printf '%s\n' '=== AUTHORIZATION DB ==='; python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); print("STATUS_COUNTS",c.execute("SELECT status,COUNT(*) FROM operations GROUP BY status ORDER BY status").fetchall()); print("AUDIT_COUNTS",c.execute("SELECT event_type,COUNT(*) FROM audit_events GROUP BY event_type ORDER BY event_type").fetchall()); print("INTEGRITY",c.execute("PRAGMA integrity_check").fetchone()[0]); c.close()'
