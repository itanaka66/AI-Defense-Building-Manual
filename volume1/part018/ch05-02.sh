# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 5: Creating the Production DB
# Section: 5.1 Initialization
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 5 in this part

stat -c '%A %a %U:%G %s bytes %n' /opt/ai-defense-manager/data/ai-defense.db && cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect(p); print("JOURNAL_MODE:", c.execute("PRAGMA journal_mode").fetchone()[0]); print("TABLES:", ", ".join(r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name"))); c.close()'
