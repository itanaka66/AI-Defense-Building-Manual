# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 2: Connecting to TrueNAS over NFS
# Section: 2.5 Where to Mount
# Run on: pve
# Script 6 of chapter 2 in this part

echo "===== TEMPORARY MOUNT POINT ====="
findmnt /mnt
ls -ld /mnt

echo "===== PROXMOX MOUNT DIRECTORY ====="
ls -ld /mnt/pve
