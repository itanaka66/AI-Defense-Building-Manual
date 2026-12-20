# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 2: Checking What to Watch for in Production
# Section: 2.2 The Production DB
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the actual DDL and column names of audit_logs
# Changes: none (read-only)

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); r=c.execute("SELECT sql FROM sqlite_master WHERE type=\"table\" AND name=\"audit_logs\"").fetchone(); print("DDL:",repr(r[0] if r else None)); print("COLUMNS:",[repr(x[1]) for x in c.execute("PRAGMA table_info(audit_logs)")]); c.close()'
