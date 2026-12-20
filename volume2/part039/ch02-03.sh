# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 2: Registering as Proxmox Storage
# Section: 2.2 Registering
# Run on: pve
# Script 3 of chapter 2 in this part

echo "===== REGISTERED STORAGE CONFIGURATION ====="
grep -A6 -B1 -n 'truenas-backup' /etc/pve/storage.cfg

echo "===== STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo "===== BACKUP CONTENT LIST ====="
pvesm list truenas-backup

echo "===== MOUNTPOINT VERIFICATION ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== BACKUP DIRECTORY CONTENTS ====="
ls -lah /mnt/pve/backup
