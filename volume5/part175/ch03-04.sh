# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 3: Adding expire to the Executor
# Section: 3.3 Running It as a Non-root User
# Run on: LXC401
# Script 4 of chapter 3 in this part

printf '%s\n' '{"action":"expire"}' | setpriv --reuid=65534 --regid=65534 --clear-groups /usr/bin/python3 /usr/local/libexec/firewall-executor; rc=$?; printf 'NONROOT_EXIT=%s\n' "$rc"; python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); print("PRODUCTION_DB_STATUS_COUNTS",c.execute("SELECT status,COUNT(*) FROM operations GROUP BY status ORDER BY status").fetchall()); print("PRODUCTION_DB_AUDIT_COUNT",c.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]); print("PRODUCTION_DB_INTEGRITY",c.execute("PRAGMA integrity_check").fetchone()[0]); c.close()'; sha256sum /usr/local/libexec/firewall-executor.pre-expire-action
