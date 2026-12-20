# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 1: Investigating the Proxmox Side
# Section: 1.4 Where Backups Can Be Stored
# Run on: pve
# Script 6 of chapter 1 in this part

echo "===== LOCAL STORAGE FILESYSTEM ====="
df -hT /var/lib/vz

echo "===== LOCAL STORAGE MOUNT ====="
findmnt -T /var/lib/vz

echo "===== EXISTING BACKUP DIRECTORY ====="
ls -lah /var/lib/vz/dump/ 2>/dev/null
