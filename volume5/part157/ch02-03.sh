# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 157 — Chapter 2: The Recording Module
# Section: 2.3 Separating the Errors
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c 'import sqlite3; print("SQLITE_VERSION:",sqlite3.sqlite_version); print("UNIQUE:",sqlite3.SQLITE_CONSTRAINT_UNIQUE); print("PRIMARYKEY:",sqlite3.SQLITE_CONSTRAINT_PRIMARYKEY); print("FOREIGNKEY:",sqlite3.SQLITE_CONSTRAINT_FOREIGNKEY); print("CHECK:",sqlite3.SQLITE_CONSTRAINT_CHECK)'
