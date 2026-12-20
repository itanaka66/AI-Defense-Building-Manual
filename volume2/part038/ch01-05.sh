# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 1: LVM-thin Capacity
# Section: 1.3 Where Backups Are Kept, and Jobs
# Run on: pve
# Script 5 of chapter 1 in this part

echo "===== ROOT FILESYSTEM ====="
df -hT /

echo "===== BACKUP DIRECTORY ====="
df -hT /var/lib/vz
du -sh /var/lib/vz/dump

echo "===== PROXMOX STORAGE STATUS ====="
pvesm status
