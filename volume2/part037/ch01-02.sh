# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 1: Investigating the Proxmox Side
# Section: 1.2 Backup Jobs and Storage
# Run on: pve
# Script 2 of chapter 1 in this part

echo "===== POSTGRESQL VM CONFIG ====="
qm config 151 2>/dev/null

echo "===== PROXMOX BACKUP JOBS ====="
pvesh get /cluster/backup --output-format yaml 2>/dev/null

echo "===== STORAGE CONTENT TYPES ====="
pvesm status
