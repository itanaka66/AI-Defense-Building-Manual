# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 1: Backing Up LXC 109 for the First Time
# Section: 1.1 Checks Before Running
# Run on: pve
# Script 1 of chapter 1 in this part

echo "===== NFS MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE ====="
pvesm status --storage truenas-backup

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json
