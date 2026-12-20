# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 1: Investigating the Proxmox Side
# Section: 1.4 Where Backups Can Be Stored
# Run on: pve
# Script 7 of chapter 1 in this part

echo "===== LXC 109 ROOTFS USAGE ====="
pct exec 109 -- df -hT /

echo "===== POSTGRESQL DATA DIRECTORY ====="
pct exec 109 -- du -sh /var/lib/postgresql/17/main

echo "===== POSTGRESQL BACKUP-RELATED FILES ====="
pct exec 109 -- du -sh /var/backups /var/lib/postgresql
