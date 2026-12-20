# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 1: Backup Before the Migration
# Section: 1.2 Taking the Backup
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a backup of the production DB right before the migration
# Changes: creates a new backup file (the production DB is not changed)

umask 077 && backup="/var/backups/ai-defense-manager/daily/ai-defense-pre-migration-$(date -u +%Y%m%dT%H%M%SZ).db" && /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3,sys; src=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro", uri=True); dst=sqlite3.connect(sys.argv[1]); src.backup(dst); dst.close(); src.close()' "$backup" && chmod 600 "$backup" && ls -lh "$backup"
