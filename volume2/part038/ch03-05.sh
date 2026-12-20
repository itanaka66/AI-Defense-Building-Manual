# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 3: Mounting Read-Only
# Section: 3.3 Trying Again
# Run on: pve
# Script 5 of chapter 3 in this part

echo "===== NFS MOUNT STATUS ====="
findmnt -no SOURCE,FSTYPE,OPTIONS /mnt/pve/backup

echo "===== NFS DIRECTORY CONTENTS ====="
ls -lah /mnt/pve/backup

echo "===== NFS FILESYSTEM CAPACITY ====="
df -hT /mnt/pve/backup
